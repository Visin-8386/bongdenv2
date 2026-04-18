import 'package:flutter/material.dart';

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFE5E5EA),
                        image: DecorationImage(
                          image: AssetImage('lib/shared/image/nguoi.png'), // placeholder
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4159E6),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              _buildInputField(
                label: 'Full Name',
                child: const Text('Andrew Ainsley', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919))),
              ),
              const SizedBox(height: 20),

              _buildInputField(
                label: 'Email',
                child: Row(
                  children: const [
                    Icon(Icons.mail_outline_rounded, size: 20, color: Color(0xFF191919)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text('andrew.ainsley@yourdomain.com', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              _buildInputField(
                label: 'Phone Number',
                child: Row(
                  children: [
                    // A simple USA flag placeholder
                    const Text('🇺🇸', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: Color(0xFF6B7280)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('+1 111 467 378 399', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              _buildInputField(
                label: 'Gender',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Male', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919))),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 24, color: Color(0xFF6B7280)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              _buildInputField(
                label: 'Birthdate',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('12/25/1995', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919))),
                    Icon(Icons.calendar_month_outlined, size: 24, color: Color(0xFF6B7280)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF191919),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9FB),
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        ),
      ],
    );
  }
}
