import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/banner_model.dart';
import 'package:nex_ludo_777/ludo_game/res/api_urls.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_notice_bar.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeViewContent extends StatelessWidget {
  final Function(String gameType)? onPlayGame;

  const HomeViewContent({
    super.key,
    this.onPlayGame,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profile, _) {
        // Find banners by title or position from backend API list
        final topBanner = profile.topBanner;
        final leagueBanner = profile.getBannerByTitle("Nex Ludo 777 League") ?? profile.getBannerByTitle("League");
        final snakesBanner = profile.getBannerByTitle("Snakes & Ladders") ?? profile.getBannerByTitle("Snakes");
        final turboBanner = profile.getBannerByTitle("Ludo Turbo") ?? profile.getBannerByTitle("Turbo");
        final ninjaBanner = profile.getBannerByTitle("Ludo ninja") ?? profile.getBannerByTitle("Ninja");

        return RefreshIndicator(
          color: const Color(0xFF536DFE),
          onRefresh: () async {
            await profile.fetchProfile();
            await profile.fetchBanners();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Notice Bar ───────────────────────────────────────────────
                const HomeNoticeBar(),

                const SizedBox(height: 10),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Hero Banner Card: Nex Ludo 777 (Home Top Banner) ──
                      _buildDynamicBannerCard(
                        banner: topBanner,
                        fallbackTitle: "Nex Ludo 777",
                        fallbackGradient: const LinearGradient(
                          colors: [Color(0xFF0D32DB), Color(0xFF2B5BFC)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        height: 160,
                        onGameSheetTap: () => onPlayGame?.call("ludo_nexus"),
                      ),

                      const SizedBox(height: 14),

                      // ── Section Title: Top Games 🎲 ───────────────────────
                      const Row(
                        children: [
                          Text(
                            "Top Games",
                            style: TextStyle(
                              color: Color(0xFF130E2E),
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          SizedBox(width: 6),
                          Text("🎲", style: TextStyle(fontSize: 17)),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // ── Grid of Top Games ─────────────────────────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Column (Tall Card: Ludo League Banner)
                          Expanded(
                            child: _buildDynamicBannerCard(
                              banner: leagueBanner,
                              fallbackTitle: "Nex Ludo 777 League",
                              fallbackGradient: const LinearGradient(
                                colors: [Color(0xFF0B0924), Color(0xFF1B1647)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              height: 310,
                              topBadge: _buildCoinBadge(),
                              onGameSheetTap: () => onPlayGame?.call("ludo_nexus_league"),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Right Column (2 Cards: Snakes & Ladders, Ludo Turbo)
                          Expanded(
                            child: Column(
                              children: [
                                _buildDynamicBannerCard(
                                  banner: snakesBanner,
                                  fallbackTitle: "Snakes & Ladders",
                                  fallbackGradient: const LinearGradient(
                                    colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
                                  ),
                                  height: 148,
                                  onGameSheetTap: () => onPlayGame?.call("snakes_ladders"),
                                ),
                                const SizedBox(height: 14),
                                _buildDynamicBannerCard(
                                  banner: turboBanner,
                                  fallbackTitle: "Ludo Turbo",
                                  fallbackGradient: const LinearGradient(
                                    colors: [Color(0xFF120E2B), Color(0xFF241D50)],
                                  ),
                                  height: 148,
                                  onGameSheetTap: () => onPlayGame?.call("ludo_turbo"),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // ── Ludo Ninja Card ───────────────────────────────────
                      _buildDynamicBannerCard(
                        banner: ninjaBanner,
                        fallbackTitle: "Ludo ninja",
                        fallbackGradient: const LinearGradient(
                          colors: [Color(0xFF140D2E), Color(0xFF2E1C5E)],
                        ),
                        height: 155,
                        onGameSheetTap: () {
                          // Tap action disabled / commented out for Ludo Ninja as requested
                          // onPlayGame?.call("ludo_ninja");
                        },
                      ),

                      const SizedBox(height: 14),

                      // ── Sports Prediction Card ────────────────────────────
                      _buildGameCard(
                        title: "SPORTS PREDICTION",
                        subtitle: "Pick your XI. Play free.",
                        buttonText: "EXPLORE MATCHES >",
                        height: 155,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F0B38), Color(0xFF381577)],
                        ),
                        onTap: () {
                          // Tap action disabled / commented out for Sports Prediction as requested
                          // onPlayGame?.call("sports_prediction");
                        },
                      ),

                      const SizedBox(height: 70), // Space for floating bottom navbar
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDynamicBannerCard({
    required BannerModel? banner,
    required String fallbackTitle,
    required Gradient fallbackGradient,
    required double height,
    Widget? topBadge,
    required VoidCallback onGameSheetTap,
  }) {
    final hasImage = banner != null && banner.imageUrl.isNotEmpty;
    final fullImageUrl = hasImage
        ? (banner.imageUrl.startsWith('http')
            ? banner.imageUrl
            : '${ApiUrls.baseUrl}${banner.imageUrl}')
        : '';
    final hasRedirect = banner != null &&
        banner.redirectUrl != null &&
        banner.redirectUrl!.trim().isNotEmpty;

    VoidCallback? handleTap;
    final targetRedirectUrl = banner?.redirectUrl;
    if (hasRedirect && targetRedirectUrl != null && targetRedirectUrl.isNotEmpty) {
      handleTap = () async {
        final url = Uri.parse(targetRedirectUrl);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        }
      };
    } else {
      handleTap = onGameSheetTap;
    }

    final shimmerPlaceholder = BannerShimmerWidget(fallbackGradient: fallbackGradient);

    return GestureDetector(
      onTap: handleTap,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Pure Image from Backend API with Shimmer Loading Placeholder
              if (hasImage)
                CachedNetworkImage(
                  imageUrl: fullImageUrl,
                  imageBuilder: (context, imageProvider) => Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                  placeholder: (context, url) => shimmerPlaceholder,
                  errorWidget: (context, url, error) => Container(
                    decoration: BoxDecoration(gradient: fallbackGradient),
                  ),
                )
              else
                shimmerPlaceholder,

              if (topBadge != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: topBadge,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameCard({
    required String title,
    String? subtitle,
    required String buttonText,
    required double height,
    required Gradient gradient,
    Widget? topBadge,
    required VoidCallback onTap,
  }) {
    return Container(
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (topBadge != null)
            Positioned(
              top: 0,
              right: 0,
              child: topBadge,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                  fontFamily: 'Poppins',
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 11,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
              const SizedBox(height: 8),
              SizedBox(
                height: 28,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD700),
                    foregroundColor: const Color(0xFF130E2E),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    buttonText,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoinBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD700),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🪙', style: TextStyle(fontSize: 11)),
          SizedBox(width: 3),
          Text(
            'WIN CASH',
            style: TextStyle(
              color: Color(0xFF130E2E),
              fontSize: 9,
              fontWeight: FontWeight.w900,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}

class BannerShimmerWidget extends StatefulWidget {
  final Gradient? fallbackGradient;
  const BannerShimmerWidget({super.key, this.fallbackGradient});

  @override
  State<BannerShimmerWidget> createState() => _BannerShimmerWidgetState();
}

class _BannerShimmerWidgetState extends State<BannerShimmerWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, -0.3),
              end: Alignment(_animation.value, 0.3),
              colors: const [
                Color(0xFF130F33),
                Color(0xFF2E266B),
                Color(0xFF130F33),
              ],
            ),
          ),
        );
      },
    );
  }
}
