import 'package:flutter/material.dart';

class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.shortLabel,
    required this.onPressed,
  });

  final String label;
  final String shortLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: const BorderSide(color: Color(0xFFE3E8E4)),
        backgroundColor: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F4F2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              shortLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF102A1E),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF102A1E),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
