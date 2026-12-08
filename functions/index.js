/**
 * DigitalAds weekly sales admin payout (RazorpayX, UPI).
 *
 * 1. weeklyPayout  - runs every Wednesday 10:00 IST. For each sales admin
 *                    with a saved UPI ID and a balance >= MIN_PAYOUT it
 *                    debits the wallet, writes a record in
 *                    sales_admin_withdrawals and sends the payout.
 * 2. razorpayWebhook - Razorpay calls this with the final status
 *                    (processed / failed / reversed). Failed payouts are
 *                    refunded to the wallet.
 *
 * Secrets (never put these in the app or in this file):
 *   RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET,
 *   RAZORPAY_ACCOUNT_NUMBER  (your RazorpayX account number),
 *   RAZORPAY_WEBHOOK_SECRET
 */

const { onSchedule } = require('firebase-functions/v2/scheduler');
const { onRequest } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const admin = require('firebase-admin');
const crypto = require('crypto');

admin.initializeApp();
const db = admin.database();

// Home page banner payments (Razorpay Checkout) live in their own file.
const bannerPayments = require('./banner_payments');
exports.createBannerOrder = bannerPayments.createBannerOrder;
exports.verifyBannerPayment = bannerPayments.verifyBannerPayment;

const KEY_ID = defineSecret('RAZORPAY_KEY_ID');
const KEY_SECRET = defineSecret('RAZORPAY_KEY_SECRET');
const ACCOUNT_NUMBER = defineSecret('RAZORPAY_ACCOUNT_NUMBER');
const WEBHOOK_SECRET = defineSecret('RAZORPAY_WEBHOOK_SECRET');

const MIN_PAYOUT = 100; // rupees
const NODE = 'sales_admin_withdrawals';
const UPI_PATTERN = /^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$/;

// Wednesday 10:00 India time. For testing, temporarily change the cron.
const PAYOUT_CRON = '0 10 * * 3';

// TESTING ONLY: put one sales admin uid here so only that admin is paid.
// Leave as '' for real runs (everyone is paid).
const ONLY_UID = '';

function istDateKey() {
  const ist = new Date(Date.now() + 5.5 * 60 * 60 * 1000);
  return ist.toISOString().slice(0, 10).replace(/-/g, '');
}

async function pendingRequestsTotal(uid) {
  const snap = await db
    .ref(NODE)
    .orderByChild('salesAdminId')
    .equalTo(uid)
    .get();
  let total = 0;
  if (snap.exists()) {
    Object.values(snap.val()).forEach((r) => {
      if (r && r.status === 'pending' && typeof r.amount === 'number') {
        total += r.amount;
      }
    });
  }
  return total;
}

async function callRazorpay({ record, recordKey, uid, profile }) {
  const auth = Buffer.from(`${KEY_ID.value()}:${KEY_SECRET.value()}`).toString(
    'base64'
  );

  const phoneDigits = String(profile.phone || '')
    .replace(/\D/g, '')
    .slice(-10);

  const body = {
    account_number: ACCOUNT_NUMBER.value(),
    amount: Math.round(record.amount * 100), // paise
    currency: 'INR',
    mode: 'UPI',
    purpose: 'payout',
    queue_if_low_balance: false,
    reference_id: recordKey,
    narration: 'DigitalAds bonus',
    fund_account: {
      account_type: 'vpa',
      vpa: { address: record.upiId },
      contact: {
        name: String(profile.name || 'Sales admin'),
        email: profile.email ? String(profile.email) : undefined,
        contact: phoneDigits || undefined,
        type: 'employee',
        reference_id: uid,
      },
    },
  };

  const res = await fetch('https://api.razorpay.com/v1/payouts', {
    method: 'POST',
    headers: {
      Authorization: `Basic ${auth}`,
      'Content-Type': 'application/json',
      'X-Payout-Idempotency': record.idempotencyKey,
    },
    body: JSON.stringify(body),
  });

  const data = await res.json().catch(() => ({}));
  return { ok: res.ok, status: res.status, data };
}

/** Marks a record failed and returns the money to the wallet, once only. */
async function failAndRefund(recordKey, reason) {
  const ref = db.ref(`${NODE}/${recordKey}`);
  const tx = await ref.transaction((cur) => {
    if (!cur) return; // abort
    if (cur.status === 'failed') return; // already refunded
    cur.status = 'failed';
    cur.failedAt = new Date().toISOString();
    cur.failureReason = reason || 'Payout failed';
    return cur;
  });

  if (tx.committed && tx.snapshot.val()) {
    const rec = tx.snapshot.val();
    if (rec.walletDebited === true) {
      await db
        .ref(`sales_admins/${rec.salesAdminId}/walletBalance`)
        .set(admin.database.ServerValue.increment(rec.amount));
    }
  }
}

exports.weeklyPayout = onSchedule(
  {
    schedule: PAYOUT_CRON,
    timeZone: 'Asia/Kolkata',
    secrets: [KEY_ID, KEY_SECRET, ACCOUNT_NUMBER],
    timeoutSeconds: 540,
  },
  async () => {
    const snap = await db.ref('sales_admins').get();
    if (!snap.exists()) return;

    const dateKey = istDateKey();

    for (const [uid, profile] of Object.entries(snap.val())) {
      if (ONLY_UID && uid !== ONLY_UID) continue;

      try {
        const upi = String(profile.upiId || '').trim();
        const balance =
          typeof profile.walletBalance === 'number' ? profile.walletBalance : 0;
        if (!UPI_PATTERN.test(upi)) continue;

        const amount = balance - (await pendingRequestsTotal(uid));
        if (amount < MIN_PAYOUT) continue;

        const recordKey = `w${dateKey}_${uid}`; // one payout per admin per day
        const now = new Date().toISOString();
        const record = {
          salesAdminId: uid,
          name: String(profile.name || ''),
          phone: String(profile.phone || ''),
          amount,
          upiId: upi,
          status: 'processing',
          source: 'weekly',
          walletDebited: false,
          idempotencyKey: crypto.randomUUID(),
          createdAt: now,
        };

        // 1) Create the record only if today's payout does not exist yet.
        const created = await db
          .ref(`${NODE}/${recordKey}`)
          .transaction((cur) => (cur === null ? record : undefined));
        if (!created.committed) continue;

        // 2) Debit the wallet and mark it debited in one atomic write.
        await db.ref().update({
          [`sales_admins/${uid}/walletBalance`]:
            admin.database.ServerValue.increment(-amount),
          [`${NODE}/${recordKey}/walletDebited`]: true,
        });

        // 3) Send the payout.
        const result = await callRazorpay({ record, recordKey, uid, profile });

        if (!result.ok) {
          const reason =
            (result.data.error && result.data.error.description) ||
            `HTTP ${result.status}`;
          await failAndRefund(recordKey, reason);
          continue;
        }

        const payout = result.data;
        const updates = { razorpayPayoutId: payout.id || null };
        if (payout.status === 'processed') {
          updates.status = 'paid';
          updates.paidAt = new Date().toISOString();
        }
        await db.ref(`${NODE}/${recordKey}`).update(updates);
      } catch (e) {
        // Leave the record as "processing": the webhook will settle it.
        console.error(`Payout error for ${uid}:`, e);
      }
    }
  }
);

exports.razorpayWebhook = onRequest(
  { secrets: [WEBHOOK_SECRET] },
  async (req, res) => {
    try {
      const signature = req.get('x-razorpay-signature') || '';
      const expected = crypto
        .createHmac('sha256', WEBHOOK_SECRET.value())
        .update(req.rawBody)
        .digest('hex');

      const a = Buffer.from(signature);
      const b = Buffer.from(expected);
      if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) {
        res.status(401).send('Invalid signature');
        return;
      }

      // Banner payment received (safety net if the app closed after paying).
      const payment =
        req.body &&
        req.body.payload &&
        req.body.payload.payment &&
        req.body.payload.payment.entity;
      if (payment && payment.order_id && payment.status === 'captured') {
        const orderRec = (
          await db.ref(`banner_orders/${payment.order_id}`).get()
        ).val();
        // Only trust it if the amount really matches our order.
        if (orderRec && Math.round(orderRec.amount * 100) === payment.amount) {
          await bannerPayments.activateFromPayment(payment.order_id, payment.id);
        }
        res.status(200).send('OK');
        return;
      }

      const entity =
        req.body &&
        req.body.payload &&
        req.body.payload.payout &&
        req.body.payload.payout.entity;
      if (!entity || !entity.reference_id) {
        res.status(200).send('Ignored');
        return;
      }

      const recordKey = entity.reference_id;
      const status = entity.status;

      if (status === 'processed') {
        await db.ref(`${NODE}/${recordKey}`).transaction((cur) => {
          if (!cur || cur.status !== 'processing') return;
          cur.status = 'paid';
          cur.paidAt = new Date().toISOString();
          cur.utr = entity.utr || null;
          return cur;
        });
      } else if (['failed', 'reversed', 'rejected', 'cancelled'].includes(status)) {
        const reason =
          (entity.status_details && entity.status_details.description) ||
          entity.failure_reason ||
          status;
        await failAndRefund(recordKey, reason);
      }

      res.status(200).send('OK');
    } catch (e) {
      console.error('Webhook error:', e);
      res.status(500).send('Error');
    }
  }
);