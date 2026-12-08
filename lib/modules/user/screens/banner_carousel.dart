import 'package:carousel_slider/carousel_slider.dart';
import 'package:digitalads/data/repositories/banner_repository.dart';
import 'package:digitalads/modules/admin/screens/product_status.dart';
import 'package:digitalads/modules/banner/bloc/banner_cubits.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../../../app/theme.dart';
import '../../../main.dart';

/// Sponsored banners at the top of the user home screen. Tapping a banner
/// opens that seller's ads. Shows nothing when there are no live banners.
class BannerCarousel extends StatelessWidget {
  /// Called when the user taps one of the seller's ads.
  final void Function(String adId) onOpenAd;

  const BannerCarousel({super.key, required this.onOpenAd});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BannerFeedCubit(BannerRepository()),
      child: _BannerView(onOpenAd: onOpenAd),
    );
  }
}

class _BannerView extends StatefulWidget {
  final void Function(String adId) onOpenAd;

  const _BannerView({required this.onOpenAd});

  @override
  State<_BannerView> createState() => _BannerViewState();
}

class _BannerViewState extends State<_BannerView> {
  int _index = 0;

  void _open(AppBanner b) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SellerAdsScreen(
          sellerId: b.sellerId,
          shopName: b.shopName,
          onOpenAd: widget.onOpenAd,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BannerFeedCubit, List<AppBanner>>(
      builder: (context, banners) {
        if (banners.isEmpty) return const SizedBox.shrink();

        final safeIndex = _index >= banners.length ? 0 : _index;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: [
              CarouselSlider(
                options: CarouselOptions(
                  aspectRatio: 16 / 9,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: banners.length > 1,
                  autoPlay: banners.length > 1,
                  autoPlayInterval: const Duration(seconds: 4),
                  onPageChanged: (i, _) => setState(() => _index = i),
                ),
                items: banners.map((b) {
                  return GestureDetector(
                    onTap: () => _open(b),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            b.imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: AppColors.primarySurface,
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              color: AppColors.primarySurface,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withOpacity(.65),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      b.shopName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const Text(
                                    'View ads',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 10,
                            left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(.5),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Sponsored',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (banners.length > 1) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(banners.length, (i) {
                    final active = i == safeIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primary
                            : AppColors.primary.withOpacity(.25),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// ALL ADS OF ONE SELLER (opened from a banner)
// ════════════════════════════════════════════════════════════════════════
class SellerAdsScreen extends StatelessWidget {
  final String sellerId;
  final String shopName;
  final void Function(String adId) onOpenAd;

  const SellerAdsScreen({
    super.key,
    required this.sellerId,
    required this.shopName,
    required this.onOpenAd,
  });

  /// Handles both old ads (imageUrl) and new ads (imageUrls list / map).
  String? _firstImage(Map<String, dynamic> ad) {
    final urls = ad['imageUrls'];
    if (urls is List && urls.isNotEmpty) return urls.first.toString();
    if (urls is Map && urls.isNotEmpty) return urls.values.first.toString();
    final single = (ad['imageUrl'] ?? '').toString();
    return single.isEmpty ? null : single;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textPrimary =
    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
    isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          shopName.isEmpty ? 'Ads' : shopName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseDatabase.instance
            .ref('ads')
            .orderByChild('adminId')
            .equalTo(sellerId)
            .onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final raw = snapshot.data?.snapshot.value;
          final ads = <Map<String, dynamic>>[];

          if (raw is Map) {
            for (final entry in raw.entries) {
              if (entry.value is Map) {
                final ad = Map<String, dynamic>.from(entry.value as Map);
                ad['id'] = entry.key.toString();
                if (!ProductStatus.isSold(ad)) ads.add(ad);
              }
            }
          }

          ads.sort((a, b) => (b['createdAt'] ?? '')
              .toString()
              .compareTo((a['createdAt'] ?? '').toString()));

          if (ads.isEmpty) {
            return Center(
              child: Text(
                'No ads from this shop right now',
                style: TextStyle(color: textSecondary),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ads.length,
            itemBuilder: (context, index) {
              final ad = ads[index];
              final image = _firstImage(ad);
              final offer = (ad['offer'] ?? '').toString();

              return GestureDetector(
                onTap: () => onOpenAd(ad['id'].toString()),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: image == null
                            ? Container(
                          width: 84,
                          height: 84,
                          color: AppColors.primarySurface,
                          child: const Icon(
                            Icons.campaign_outlined,
                            color: AppColors.primary,
                          ),
                        )
                            : Image.network(
                          image,
                          width: 84,
                          height: 84,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 84,
                            height: 84,
                            color: AppColors.primarySurface,
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (ad['title'] ?? '').toString(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                            if (offer.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                '🎯 $offer',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              (ad['location'] ?? '').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: textSecondary,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}