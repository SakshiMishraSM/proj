import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'color_palette_data.dart';

/// Comprehensive color palette widget with organized categories and recently used colors
class ColorPaletteWidget extends StatefulWidget {
  final Color currentColor;
  final Function(Color) onColorSelected;

  const ColorPaletteWidget({
    super.key,
    required this.currentColor,
    required this.onColorSelected,
  });

  @override
  State<ColorPaletteWidget> createState() => _ColorPaletteWidgetState();
}

class _ColorPaletteWidgetState extends State<ColorPaletteWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Color> _recentColors = [];
  static const String _recentColorsKey = 'recent_text_colors';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: ColorPaletteData.colorCategories.length + 1, // +1 for recent colors
      vsync: this,
    );
    _loadRecentColors();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRecentColors() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recentColorStrings = prefs.getStringList(_recentColorsKey) ?? [];
      
      setState(() {
        _recentColors = recentColorStrings
            .map((colorString) => Color(int.parse(colorString)))
            .toList();
      });
    } catch (e) {
      debugPrint('Error loading recent colors: $e');
    }
  }

  Future<void> _saveRecentColors() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recentColorStrings = _recentColors
          .map((color) => color.value.toString())
          .toList();
      
      await prefs.setStringList(_recentColorsKey, recentColorStrings);
    } catch (e) {
      debugPrint('Error saving recent colors: $e');
    }
  }

  void _addToRecentColors(Color color) {
    setState(() {
      // Remove if already exists
      _recentColors.removeWhere((c) => c.value == color.value);
      // Add to beginning
      _recentColors.insert(0, color);
      // Keep only last 24 colors
      if (_recentColors.length > 24) {
        _recentColors = _recentColors.take(24).toList();
      }
    });
    _saveRecentColors();
  }

  void _onColorTap(Color color) {
    _addToRecentColors(color);
    widget.onColorSelected(color);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(),
          
          // Tab bar
          _buildTabBar(),
          
          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRecentColorsTab(),
                ...ColorPaletteData.colorCategories.entries
                    .map((entry) => _buildColorGrid(entry.value))
                    ,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Current color preview
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.currentColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
          const SizedBox(width: 12),
          
          // Color info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Color',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                Text(
                  ColorPaletteData.getColorHex(widget.currentColor),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Close button
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.close,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final tabNames = ['Recent', ...ColorPaletteData.colorCategories.keys];
    
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: Colors.white,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white60,
        labelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        tabs: tabNames
            .map((name) => Tab(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(name),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildRecentColorsTab() {
    if (_recentColors.isEmpty) {
      return _buildEmptyRecentColors();
    }

    return _buildColorGrid(_recentColors);
  }

  Widget _buildEmptyRecentColors() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 48,
            color: Colors.white38,
          ),
          const SizedBox(height: 16),
          Text(
            'No Recent Colors',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Colors you select will appear here',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildColorGrid(List<Color> colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.0,
        ),
        itemCount: colors.length,
        itemBuilder: (context, index) {
          final color = colors[index];
          final isSelected = color.value == widget.currentColor.value;
          
          return _buildColorItem(color, isSelected);
        },
      ),
    );
  }

  Widget _buildColorItem(Color color, bool isSelected) {
    return GestureDetector(
      onTap: () => _onColorTap(color),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.3),
            width: isSelected ? 3 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
            if (isSelected)
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.5),
                blurRadius: 8,
                offset: const Offset(0, 0),
              ),
          ],
        ),
        child: isSelected
            ? Center(
                child: Icon(
                  Icons.check,
                  color: _getContrastColor(color),
                  size: 20,
                ),
              )
            : null,
      ),
    );
  }

  Color _getContrastColor(Color color) {
    // Calculate luminance to determine if we should use black or white text
    double luminance = (0.299 * color.r + 0.587 * color.g + 0.114 * color.b) / 255;
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}