import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; ///

class PersonaCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool useShadow; //
  final VoidCallback? onDelete; //

  const PersonaCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.useShadow = false, //
    this.onDelete, //

  });

///
  @override
  State<PersonaCard> createState() => _PersonaCardState();
}

class _PersonaCardState extends State<PersonaCard> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) {
    setState(() => _scale = 0.97);
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _scale = 1.0);
  }

  void _onTapCancel() {
    setState(() => _scale = 1.0);
  }
///

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: InkWell(
        onTap: widget.onTap,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(22),
            boxShadow: widget.useShadow
                ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ]
                : [],
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 26,
                color: Colors.black87, ///
              ),
              const SizedBox(width: 16),
              Text(
                widget.title,
                style: GoogleFonts.inter(  ///
                  color: Colors.black87, ///
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              const Spacer(),

              if (widget.onDelete != null) ///
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white70),
                  onPressed: widget.onDelete,
                )
              else
                const Icon(Icons.chevron_right, color: Colors.white70),
              ///
            ],
          ),
        ),
      ),
    );
  }
}