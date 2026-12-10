import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    _nameCtrl = TextEditingController(text: profile.userName);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (profile.profileData == null) {
        profile.fetchProfile();
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(ProfileProvider profile) async {
    if (_isSaving || profile.profileLoading) return;

    final newName = _nameCtrl.text.trim();
    if (newName.isEmpty) {
      AppToast.showError(context, "Name cannot be empty");
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final ok = await profile.updateProfile(username: newName);
      if (!mounted) return;

      if (ok) {
        AppToast.showSuccess(context, "Profile updated successfully!");
        Navigator.pop(context);
      } else {
        AppToast.showError(
          context,
          profile.updateErrorMessage ?? "Failed to update profile",
        );
      }
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, "Error: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF130E2E),
              size: 20,
            ),
          ),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: Color(0xFF130E2E),
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: Consumer<ProfileProvider>(
        builder: (ctx, profile, _) {
          final phone = profile.userPhone.isNotEmpty ? profile.userPhone : '7271023722';
          final avatarsList = profile.apiAvatars;
          final previewAvatarUrl = profile.selectedAvatar != null
              ? profile.avatarUrl(profile.selectedAvatar?.avatar)
              : profile.currentAvatarUrl;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top Avatar Live Preview Circle ─────────────────────
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFE8EAF6),
                          border: Border.all(
                            color: const Color(0xFF536DFE),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF536DFE).withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: previewAvatarUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: previewAvatarUrl,
                                  fit: BoxFit.cover,
                                  fadeInDuration: const Duration(milliseconds: 100),
                                  fadeOutDuration: const Duration(milliseconds: 100),
                                  placeholder: (_, __) => Container(color: const Color(0xFFE8EAF6)),
                                  errorWidget: (_, __, ___) => const Icon(
                                    Icons.person_rounded,
                                    color: Color(0xFF536DFE),
                                    size: 52,
                                  ),
                                )
                              : const Icon(
                                  Icons.person_rounded,
                                  color: Color(0xFF536DFE),
                                  size: 52,
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF536DFE),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── CHOOSE AVATAR Section Card ─────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "CHOOSE AVATAR",
                        style: TextStyle(
                          color: Color(0xFF8E8EA9),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Avatar 5-column Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: avatarsList.length,
                        itemBuilder: (context, i) {
                          final av = avatarsList[i];
                          final isSel = (profile.selectedAvatar?.id == av.id) ||
                              (profile.selectedAvatar == null &&
                                  profile.profileData?.avatar == av.avatar);

                          final imgUrl = profile.avatarUrl(av.avatar);

                          return GestureDetector(
                            onTap: () => profile.selectAvatarLocally(av),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSel
                                      ? const Color(0xFF536DFE)
                                      : Colors.transparent,
                                  width: 2.8,
                                ),
                                boxShadow: isSel
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF536DFE).withOpacity(0.35),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: ClipOval(
                                child: imgUrl.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: imgUrl,
                                        fit: BoxFit.cover,
                                        fadeInDuration: const Duration(milliseconds: 100),
                                        fadeOutDuration: const Duration(milliseconds: 100),
                                        placeholder: (_, __) => Container(color: Colors.grey.shade200),
                                        errorWidget: (_, __, ___) => Container(
                                          color: const Color(0xFFE8EAF6),
                                          child: Center(
                                            child: Text(
                                              '${i + 1}',
                                              style: const TextStyle(
                                                color: Color(0xFF536DFE),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    : Container(
                                        color: const Color(0xFFE8EAF6),
                                        child: const Icon(Icons.person, color: Color(0xFF536DFE)),
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── FULL NAME & PHONE Form Card ─────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // FULL NAME
                      const Text(
                        "FULL NAME",
                        style: TextStyle(
                          color: Color(0xFF8E8EA9),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 8),

                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6FC),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TextField(
                          controller: _nameCtrl,
                          style: const TextStyle(
                            color: Color(0xFF130E2E),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            fontFamily: 'Poppins',
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              color: Color(0xFFC4C8D8),
                              size: 20,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            hintText: "Enter Full Name",
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // PHONE NUMBER
                      const Text(
                        "PHONE NUMBER",
                        style: TextStyle(
                          color: Color(0xFF8E8EA9),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 8),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6FC),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.smartphone_rounded,
                              color: Color(0xFFC4C8D8),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              phone,
                              style: const TextStyle(
                                color: Color(0xFF8E8EA9),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Text(
                          "Phone number cannot be changed.",
                          style: TextStyle(
                            color: Color(0xFF8E8EA9),
                            fontSize: 11,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // SAVE CHANGES Button with Debounce Lock & Loading Indicator
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: (_isSaving || profile.profileLoading)
                              ? null
                              : () => _saveProfile(profile),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF536DFE),
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: const Color(0xFF536DFE).withOpacity(0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: (_isSaving || profile.profileLoading)
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "SAVE CHANGES",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.save_outlined, size: 20),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }
}
