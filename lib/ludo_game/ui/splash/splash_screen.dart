import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nex_ludo_777/ludo_game/res/app_router.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/service/update_service.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:provider/provider.dart';

class AppConfig {
  static const int appVersion = 1; // Current local app version integer
  static const String appVersionName = "1.0.0";
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  bool _isForceUpdate = false;
  double? _downloadProgress;
  String? _downloadedApkPath;
  String? _errorMessage;
  String _downloadUrl = "";
  String _appName = "";

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));

    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVersionAndLogin();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkVersionAndLogin() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final profileProvider = context.read<ProfileProvider>();
    final userProvider = context.read<UserProvider>();

    try {
      // Fetch settings dynamically to check latest_version / app_version & apk_link
      await profileProvider.fetchSettings(force: true);
      if (!mounted) return;

      final serverVerStr = profileProvider.latestAppVersion;
      final int latestVersion = int.tryParse(serverVerStr) ?? AppConfig.appVersion;
      final String apkLink = profileProvider.apkLink;
      final String appNameStr = profileProvider.appNameSetting;

      final bool isOutdated = AppConfig.appVersion < latestVersion;
      final bool forceFlag = profileProvider.forceUpdate;

      if (isOutdated || forceFlag) {
        if (!mounted) return;
        setState(() {
          _isForceUpdate = true;
          _downloadUrl = apkLink;
          _appName = appNameStr;
        });

        _startDownload();
        return; // STOP NAVIGATION TO MAIN APP
      }
    } catch (e) {
      if (kDebugMode) print('Error checking app version: $e');
    }

    // Normal Login Navigation
    try {
      final isLoggedIn = await userProvider.loadUser();
      if (!mounted) return;

      if (isLoggedIn) {
        await profileProvider.fetchProfile();
        if (!mounted) return;
        context.go(AppRouter.home);
      } else {
        context.go(AppRouter.login);
      }
    } catch (e) {
      if (!mounted) return;
      context.go(AppRouter.login);
    }
  }

  Future<void> _startDownload() async {
    setState(() {
      _downloadProgress = 0.0;
      _errorMessage = null;
    });

    final path = await UpdateService.downloadApk(
      downloadUrl: _downloadUrl,
      onProgress: (p) {
        if (mounted) setState(() => _downloadProgress = p);
      },
      onError: (err) {
        if (mounted) {
          setState(() {
            _downloadProgress = null;
            _errorMessage = err;
          });
        }
      },
    );

    if (path != null && mounted) {
      setState(() {
        _downloadProgress = 1.0;
        _downloadedApkPath = path;
      });

      UpdateService.installApk(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isForceUpdate,
      child: Scaffold(
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF060412),
                  Color(0xFF0E0926),
                  Color(0xFF160E36),
                  Color(0xFF090618),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isForceUpdate) ...[
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF536DFE).withOpacity(0.12),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF536DFE).withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.system_update_rounded,
                                  size: 64,
                                  color: Color(0xFF536DFE),
                                ),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                "Update Required",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "A new version of the app is available. Please update to continue playing.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: Colors.white60,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              const SizedBox(height: 28),

                              if (_downloadProgress != null && _downloadProgress! < 1.0) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: _downloadProgress,
                                    minHeight: 10,
                                    backgroundColor: Colors.white12,
                                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF536DFE)),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "Downloading: ${(_downloadProgress! * 100).toStringAsFixed(0)}%",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF536DFE),
                                    fontSize: 14,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ] else if (_downloadedApkPath != null) ...[
                                const Text(
                                  "Update downloaded successfully!",
                                  style: TextStyle(
                                    color: Color(0xFF00E676),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  "If prompted, allow 'Install unknown apps' permission in Settings.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12, color: Colors.white54, fontFamily: 'Poppins'),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton.icon(
                                    onPressed: () => UpdateService.installApk(_downloadedApkPath!),
                                    icon: const Icon(Icons.install_mobile_rounded, color: Colors.white),
                                    label: const Text(
                                      "Install Update Now",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF536DFE),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                              ] else if (_errorMessage != null) ...[
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontFamily: 'Poppins'),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton.icon(
                                    onPressed: _startDownload,
                                    icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                                    label: const Text(
                                      "Retry Download",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF536DFE),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ] else ...[
                              Image.asset(
                                "assets/uiImage/ludo_logo.png",
                                width: MediaQuery.of(context).size.width * 0.65,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 12),
                              ConstText(
                                text: "PREMIUM GAMING",
                                color: const Color(0xFF9E87F5),
                                fontSize: 12,
                                letterSpacing: 3.0,
                                fontWeight: FontWeight.w700,
                              ),
                              const SizedBox(height: 8),
                              const ConstText(
                                text: "Play • Compete • Win",
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Text(
                        _appName.isNotEmpty
                            ? "Current version : ${AppConfig.appVersion} | $_appName"
                            : "Current version : ${AppConfig.appVersion}",
                        style: const TextStyle(fontSize: 11, color: Colors.white54, fontFamily: 'Poppins'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
