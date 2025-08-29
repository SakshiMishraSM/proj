import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BackConfirmationDialog extends StatefulWidget {
  final VoidCallback onDiscard;
  final VoidCallback onDone;
  final VoidCallback onCancel;

  const BackConfirmationDialog({
    Key? key,
    required this.onDiscard,
    required this.onDone,
    required this.onCancel,
  }) : super(key: key);

  @override
  _BackConfirmationDialogState createState() => _BackConfirmationDialogState();
}

class _BackConfirmationDialogState extends State<BackConfirmationDialog>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  
  bool _showDoneAndCancel = false;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onDiscardTap() {
    setState(() {
      _showDoneAndCancel = true;
    });
    _slideController.forward();
    _fadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Discard Button
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            transform: Matrix4.translationValues(
              _showDoneAndCancel ? -60.0 : 0.0,
              0.0,
              0.0,
            ),
            child: GestureDetector(
              onTap: _showDoneAndCancel ? widget.onDiscard : _onDiscardTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B6B),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Discard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Done and Cancel buttons (animated)
          if (_showDoneAndCancel) ...[
            const SizedBox(width: 12),
            
            // Done Button
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: GestureDetector(
                  onTap: widget.onDone,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Cancel Button
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: GestureDetector(
                  onTap: widget.onCancel,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF757575),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Mixin to handle back confirmation logic
mixin BackConfirmationMixin<T extends StatefulWidget> on State<T> {
  bool _showBackConfirmation = false;
  
  void showBackConfirmation() {
    setState(() {
      _showBackConfirmation = true;
    });
  }
  
  void hideBackConfirmation() {
    setState(() {
      _showBackConfirmation = false;
    });
  }
  
  Widget buildBackConfirmationOverlay({
    required VoidCallback onDiscard,
    required VoidCallback onDone,
    required VoidCallback onCancel,
  }) {
    if (!_showBackConfirmation) return const SizedBox.shrink();
    
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: Center(
          child: BackConfirmationDialog(
            onDiscard: () {
              hideBackConfirmation();
              onDiscard();
            },
            onDone: () {
              hideBackConfirmation();
              onDone();
            },
            onCancel: () {
              hideBackConfirmation();
              onCancel();
            },
          ),
        ),
      ),
    );
  }
}