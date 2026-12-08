/**
 * DigitalAds home page banner payments (Razorpay Checkout).
 *
 * createBannerOrder     (app calls)  creates a Razorpay order for the price set
 *                                    by the Super Admin and remembers who is
 *                                    paying and which image they chose.
 * verifyBannerPayment   (app calls)  checks the Razorpay signature after the
 *                                    seller pays and makes the banner live.
 * activateFromPayment   (webhook)    safety net: if the app was closed right
 *                                    after paying, Razorpay's webhook still
 *                                    makes the banner live.
 *
 * The price, the signature check and the going-live step all happen here on
 * the server, so a seller can never fake a payment from the app.
 *
 * Secrets: RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET (same ones as the payout code).
 */

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const admin = require('firebase-admin');
const crypto = require('crypto');

if (!admin.apps.length) admin.initializeApp();
const db = admin.database();

const KEY_ID = defineSecret('RAZORPAY_KEY_ID');
const KEY_SECRET = defineSecret('RAZORPAY_KEY_SECRET');

const BANNER_DAYS = 3;
const DAY_MS = 24 * 60 * 60 * 1000;

function basicAuth() {
  return Buffer.from(`${KEY_ID.value()}:${KEY_SECRET.value()}`).toString(
    'base64'
  );
}

/** Banner that is active and has not ended yet, for this seller (or null). */
async function liveBannerOf(uid) {
  const snap = await db
    .ref('banners')
    .orderByChild('sellerId')
    .equalTo(uid)
    .get();
  if (!snap.exists()) return null;
  const now = Date.now();
  for (const b of Object.values(snap.val())) {
    if (b && b.status === 'active' && Date.parse(b.endAt) > now) return b;
  }
  return null;
}

async function shopNameOf(uid) {
  for (const path of [
    `sellers/${uid}/shopName`,
    `admins/${uid}/businessName`,
    `admins/${uid}/name`,
    `users/${uid}/name`,
  ]) {
    const v = ((await db.ref(path).get()).val() || '').toString().trim();
    if (v) return v;
  }
  return 'Shop';
}

async function shopLocationOf(uid) {
  const snap = await db
    .ref('ads')
    .orderByChild('adminId')
    .equalTo(uid)
    .limitToLast(1)
    .get();
  if (snap.exists()) {
    for (const v of Object.values(snap.val())) {
      if (v && typeof v.latitude === 'number' && typeof v.longitude === 'number') {
        return { latitude: v.latitude, longitude: v.longitude };
      }
    }
  }
  return {};
}

/**
 * Makes the banner live. Safe to call many times for the same order
 * (app + webhook both call it): the banner is created only once.
 */
async function activateFromPayment(orderId, paymentId) {
  const orderRef = db.ref(`banner_orders/${orderId}`);

  // Claim the order once.
  const tx = await orderRef.transaction((cur) => {
    if (!cur) return; // unknown order -> abort
    if (cur.status === 'paid') return; // already done -> abort
    cur.status = 'paid';
    cur.paymentId = paymentId;
    cur.paidAt = new Date().toISOString();
    return cur;
  });
  if (!tx.committed) return false;

  const order = tx.snapshot.val();
  const now = Date.now();
  const location = await shopLocationOf(order.sellerId);

  await db.ref(`banners/${orderId}`).set({
    sellerId: order.sellerId,
    shopName: await shopNameOf(order.sellerId),
    imageUrl: order.imageUrl,
    amount: order.amount,
    days: BANNER_DAYS,
    status: 'active',
    paymentId,
    utr: paymentId, // shown as "Transaction ID" in the Super Admin screen
    createdAt: new Date(now).toISOString(),
    startAt: new Date(now).toISOString(),
    endAt: new Date(now + BANNER_DAYS * DAY_MS).toISOString(),
    ...location,
  });
  return true;
}

exports.activateFromPayment = activateFromPayment;

exports.createBannerOrder = onCall(
  { secrets: [KEY_ID, KEY_SECRET] },
  async (request) => {
    const uid = request.auth && request.auth.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Please sign in.');

    const imageUrl = String((request.data && request.data.imageUrl) || '');
    if (!/^https:\/\//.test(imageUrl)) {
      throw new HttpsError('invalid-argument', 'Banner image is missing.');
    }

    const price = (await db.ref('config/bannerPrice').get()).val();
    if (typeof price !== 'number' || price <= 0) {
      throw new HttpsError('failed-precondition', 'Banner booking is not open yet.');
    }

    if (await liveBannerOf(uid)) {
      throw new HttpsError(
        'failed-precondition',
        'You already have a banner running. Book again after it ends.'
      );
    }

    const res = await fetch('https://api.razorpay.com/v1/orders', {
      method: 'POST',
      headers: {
        Authorization: `Basic ${basicAuth()}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        amount: Math.round(price * 100), // paise
        currency: 'INR',
        receipt: `bn_${Date.now()}`,
        notes: { sellerId: uid, purpose: 'home_banner' },
      }),
    });
    const order = await res.json().catch(() => ({}));
    if (!res.ok || !order.id) {
      console.error('Razorpay order error:', res.status, order);
      throw new HttpsError('internal', 'Could not start the payment. Try again.');
    }

    await db.ref(`banner_orders/${order.id}`).set({
      sellerId: uid,
      imageUrl,
      amount: price,
      status: 'created',
      createdAt: new Date().toISOString(),
    });

    return { orderId: order.id, keyId: KEY_ID.value(), amount: order.amount };
  }
);

exports.verifyBannerPayment = onCall(
  { secrets: [KEY_ID, KEY_SECRET] },
  async (request) => {
    const uid = request.auth && request.auth.uid;
    if (!uid) throw new HttpsError('unauthenticated', 'Please sign in.');

    const { orderId, paymentId, signature } = request.data || {};
    if (!orderId || !paymentId || !signature) {
      throw new HttpsError('invalid-argument', 'Payment details are missing.');
    }

    const expected = crypto
      .createHmac('sha256', KEY_SECRET.value())
      .update(`${orderId}|${paymentId}`)
      .digest('hex');
    const a = Buffer.from(String(signature));
    const b = Buffer.from(expected);
    if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) {
      throw new HttpsError('permission-denied', 'Payment could not be verified.');
    }

    const order = (await db.ref(`banner_orders/${orderId}`).get()).val();
    if (!order || order.sellerId !== uid) {
      throw new HttpsError('permission-denied', 'This payment is not yours.');
    }

    await activateFromPayment(orderId, paymentId);
    return { ok: true };
  }
);
