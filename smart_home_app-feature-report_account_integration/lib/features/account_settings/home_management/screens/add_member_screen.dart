import 'package:flutter/material.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  int _selectedTabIndex = 0; // 0 for Email, 1 for QR Code
  int _selectedRoleIndex = 1; // 0 for Admin, 1 for Member
  final TextEditingController _emailController = TextEditingController(text: 'sarah.wilona@yourdomain.com');

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Member',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Custom Tabs
                    Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedTabIndex = 0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _selectedTabIndex == 0 ? const Color(0xFF4159E6) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Invite via Email',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: _selectedTabIndex == 0 ? FontWeight.w600 : FontWeight.w500,
                                    color: _selectedTabIndex == 0 ? Colors.white : const Color(0xFF191919),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedTabIndex = 1),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _selectedTabIndex == 1 ? const Color(0xFF4159E6) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Invite via QR Code',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: _selectedTabIndex == 1 ? FontWeight.w600 : FontWeight.w500,
                                    color: _selectedTabIndex == 1 ? Colors.white : const Color(0xFF191919),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Main Content Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_selectedTabIndex == 0) ...[
                            const Text(
                              'Email',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF191919),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9F9FB),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TextField(
                                controller: _emailController,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  icon: Icon(Icons.mail_outline_rounded, color: Color(0xFF191919), size: 20),
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF191919),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                          ] else ...[
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFF3F4F6)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: Image.network(
                                    'https://api.qrserver.com/v1/create-qr-code/?size=300x300&data=F6Z9K4X7',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFF3F4F6)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'F6Z9K4X7',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF191919),
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Invitation Code',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],
                          
                          // Select Role Section
                          Row(
                            children: [
                              const Text(
                                'Select Role',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  height: 1,
                                  color: const Color(0xFFF3F4F6),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Admin Role
                          GestureDetector(
                            onTap: () => setState(() => _selectedRoleIndex = 0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  margin: const EdgeInsets.only(top: 2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _selectedRoleIndex == 0 ? const Color(0xFF4159E6) : const Color(0xFFD1D5DB),
                                      width: _selectedRoleIndex == 0 ? 6 : 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Admin',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF191919),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Manage devices & rooms, manage members, & manage smart scenes',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xFF6B7280),
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Member Role
                          GestureDetector(
                            onTap: () => setState(() => _selectedRoleIndex = 1),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  margin: const EdgeInsets.only(top: 2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _selectedRoleIndex == 1 ? const Color(0xFF4159E6) : const Color(0xFFD1D5DB),
                                      width: _selectedRoleIndex == 1 ? 6 : 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Member',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF191919),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Use devices, use smart scenes',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xFF6B7280),
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Bottom Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: _selectedTabIndex == 0 ? _showSuccessDialog : () => _showShareDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4159E6),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  _selectedTabIndex == 0 ? 'Send Invite' : 'Share Invite',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showShareDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E5EA),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Share',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF191919),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  const Text(
                    'Recent people',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Container(height: 1, color: const Color(0xFFF3F4F6))),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildSharePerson(dialogContext, 'Jenny\nWilson', 'lib/shared/image/nguoi.png', Icons.chat_bubble, const Color(0xFF25D366)),
                    const SizedBox(width: 20),
                    _buildSharePerson(dialogContext, 'Kristin\nWatson', 'lib/shared/image/nguoi.png', Icons.facebook, const Color(0xFF1877F2)),
                    const SizedBox(width: 20),
                    _buildSharePerson(dialogContext, 'Clinton\nMcclure', 'lib/shared/image/nguoi.png', Icons.camera_alt, const Color(0xFFE4405F)),
                    const SizedBox(width: 20),
                    _buildSharePerson(dialogContext, 'Sarah\nWilona', 'lib/shared/image/nguoi.png', Icons.chat_bubble, const Color(0xFF25D366)),
                    const SizedBox(width: 20),
                    _buildSharePerson(dialogContext, 'Alex\nHers', 'lib/shared/image/nguoi.png', null, null),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  const Text(
                    'Social media',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Container(height: 1, color: const Color(0xFFF3F4F6))),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 90,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildSocialApp(dialogContext, 'WhatsApp', Icons.chat_bubble, const Color(0xFF25D366)),
                    const SizedBox(width: 24),
                    _buildSocialApp(dialogContext, 'Facebook', Icons.facebook, const Color(0xFF1877F2)),
                    const SizedBox(width: 24),
                    _buildSocialApp(dialogContext, 'Instagram', Icons.camera_alt, const Color(0xFFE4405F)),
                    const SizedBox(width: 24),
                    _buildSocialApp(dialogContext, 'Telegram', Icons.send, const Color(0xFF229ED9)),
                    const SizedBox(width: 24),
                    _buildSocialApp(dialogContext, 'Twitter', Icons.flutter_dash, const Color(0xFF1DA1F2)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSharePerson(BuildContext dialogContext, String name, String imagePath, IconData? badgeIcon, Color? badgeColor) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(dialogContext); // Close bottom sheet
        if (mounted) {
          final cleanName = name.replaceAll('\n', ' ');
          Navigator.pop(context, {
            'name': cleanName,
            'email': '${cleanName.split(' ').first.toLowerCase()}@yourdomain.com',
            'role': _selectedRoleIndex == 0 ? 'Admin' : 'Member',
            'imagePath': 'lib/shared/image/nguoi.png',
          });
        }
      },
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE5E5EA),
                  image: DecorationImage(
                    image: AssetImage(imagePath),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              if (badgeIcon != null)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(badgeIcon, size: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF191919),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialApp(BuildContext dialogContext, String name, IconData icon, Color bgColor) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(dialogContext); // Close bottom sheet
        if (mounted) {
          Navigator.pop(context, {
            'name': 'Invited via $name',
            'email': 'pending@invite.com',
            'role': _selectedRoleIndex == 0 ? 'Admin' : 'Member',
            'imagePath': 'lib/shared/image/nguoi.png',
          });
        }
      },
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF191919),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E5EA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFF4159E6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'An invitation has been sent to\n"${_emailController.text}"',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500, // Matching the rest of UI semantics
                  color: Color(0xFF191919),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        );
      },
    );
    if (mounted) {
      Navigator.pop(context, {
        'name': _emailController.text.split('@').first,
        'email': _emailController.text,
        'role': _selectedRoleIndex == 0 ? 'Admin' : 'Member',
        'imagePath': 'lib/shared/image/nguoi.png',
      });
    }
  }
}
