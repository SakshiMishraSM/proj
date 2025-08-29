import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:math' as math;

class UniversalColorPicker extends StatefulWidget {
  final Color initialColor;
  final Function(Color) onColorChanged;
  final String title;
  final bool showRecentColors;
  final bool showGradientBuilder;
  final bool showPalettes;
  final bool isFullscreen;

  const UniversalColorPicker({
    super.key,
    required this.initialColor,
    required this.onColorChanged,
    this.title = 'Color Picker',
    this.showRecentColors = true,
    this.showGradientBuilder = false,
    this.showPalettes = true,
    this.isFullscreen = false,
  });

  @override
  State<UniversalColorPicker> createState() => _UniversalColorPickerState();
}

class _UniversalColorPickerState extends State<UniversalColorPicker>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late Color _currentColor;
  late HSVColor _hsvColor;
  final TextEditingController _hexController = TextEditingController();

  static final List<Color> _recentColors = [];

  Color _gradientStart = Colors.red;
  Color _gradientEnd = Colors.blue;
  double _gradientStops = 0.5;

  @override
  void initState() {
    super.initState();
    _currentColor = widget.initialColor;
    _hsvColor = HSVColor.fromColor(_currentColor);
    _hexController.text = _colorToHex(_currentColor);

    int tabCount = 2; // Basic picker + Palettes
    if (widget.showGradientBuilder) tabCount++;
    if (widget.showRecentColors && _recentColors.isNotEmpty) tabCount++;

    _tabController = TabController(length: tabCount, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateHexField();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _hexController.dispose();
    super.dispose();
  }

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  Color _hexToColor(String hex) {
    if (hex.startsWith('#')) hex = hex.substring(1);
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  void _updateColor(Color color) {
    setState(() {
      _currentColor = color;
      _hsvColor = HSVColor.fromColor(color);
    });
    _updateHexField();
    widget.onColorChanged(color);

    if (!_recentColors.contains(color)) {
      _recentColors.insert(0, color);
      if (_recentColors.length > 20) {
        _recentColors.removeLast();
      }
    }
  }

  void _updateHexField() {
    _hexController.text = _colorToHex(_currentColor);
  }

  void _onHexChanged(String hex) {
    try {
      final color = _hexToColor(hex);
      _updateColor(color);
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Get.width < 768;
    final screenHeight = Get.height;

    if (widget.isFullscreen) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(
            widget.title,
            style: const TextStyle(color: Colors.white),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: _currentColor),
              child: const Text(
                'Done',
                style: TextStyle(color: Color(0xFFFF6B35)),
              ),
            ),
          ],
        ),
        body: _buildColorPickerContent(isMobile, screenHeight),
      );
    }

    return Container(
      height: isMobile ? screenHeight * 0.8 : screenHeight * 0.9,
      decoration: const BoxDecoration(
        color: Color(0xFF1a1a1a),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Get.back(result: _currentColor),
                  child: const Text(
                    'Done',
                    style: TextStyle(color: Color(0xFFFF6B35)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildColorPickerContent(isMobile, screenHeight)),
        ],
      ),
    );
  }

  Widget _buildColorPickerContent(bool isMobile, double screenHeight) {
    List<Widget> tabs = [
      const Tab(icon: Icon(Icons.palette), text: 'Picker'),
      const Tab(icon: Icon(Icons.grid_view), text: 'Palettes'),
    ];

    if (widget.showGradientBuilder) {
      tabs.add(const Tab(icon: Icon(Icons.gradient), text: 'Gradient'));
    }

    if (widget.showRecentColors && _recentColors.isNotEmpty) {
      tabs.add(const Tab(icon: Icon(Icons.history), text: 'Recent'));
    }

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          height: isMobile ? 60 : 80,
          decoration: BoxDecoration(
            color: _currentColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _colorToHex(_currentColor),
              style: TextStyle(
                color: _currentColor.computeLuminance() > 0.5
                    ? Colors.black
                    : Colors.white,
                fontSize: isMobile ? 14 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFFF6B35),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          labelStyle: TextStyle(fontSize: isMobile ? 10 : 12),
          tabs: tabs,
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildMainPicker(isMobile),
              _buildPalettes(isMobile),
              if (widget.showGradientBuilder) _buildGradientBuilder(isMobile),
              if (widget.showRecentColors && _recentColors.isNotEmpty)
                _buildRecentColors(isMobile),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMainPicker(bool isMobile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: isMobile ? 280 : 320,
            height: isMobile ? 280 : 320,
            child: Stack(
              alignment: Alignment.center,
              children: [
                GestureDetector(
                  onPanUpdate: _onHuePan,
                  onTapDown: _onHueTap,
                  child: CustomPaint(
                    size: Size(isMobile ? 280 : 320, isMobile ? 280 : 320),
                    painter: EnhancedHueRingPainter(_hsvColor.hue),
                  ),
                ),
                GestureDetector(
                  onPanUpdate: _onSaturationValuePan,
                  onTapDown: _onSaturationValueTap,
                  child: Container(
                    width: isMobile ? 160 : 180,
                    height: isMobile ? 160 : 180,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white,
                          HSVColor.fromAHSV(1, _hsvColor.hue, 1, 1).toColor(),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black],
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: CustomPaint(
                        painter: EnhancedSaturationValuePointerPainter(
                          _hsvColor.saturation,
                          _hsvColor.value,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildEnhancedRGBSliders(isMobile),
          const SizedBox(height: 20),
          _buildEnhancedHexInput(isMobile),
          const SizedBox(height: 20),
          _buildEnhancedOpacitySlider(isMobile),
        ],
      ),
    );
  }

  Widget _buildEnhancedRGBSliders(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            'RGB Values',
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 14 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildEnhancedColorSlider(
            'R',
            _currentColor.red.toDouble(),
            Colors.red,
            (value) => _updateColor(
              Color.fromARGB(
                _currentColor.alpha,
                value.round(),
                _currentColor.green,
                _currentColor.blue,
              ),
            ),
            isMobile,
          ),
          _buildEnhancedColorSlider(
            'G',
            _currentColor.green.toDouble(),
            Colors.green,
            (value) => _updateColor(
              Color.fromARGB(
                _currentColor.alpha,
                _currentColor.red,
                value.round(),
                _currentColor.blue,
              ),
            ),
            isMobile,
          ),
          _buildEnhancedColorSlider(
            'B',
            _currentColor.blue.toDouble(),
            Colors.blue,
            (value) => _updateColor(
              Color.fromARGB(
                _currentColor.alpha,
                _currentColor.red,
                _currentColor.green,
                value.round(),
              ),
            ),
            isMobile,
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedColorSlider(
    String label,
    double value,
    Color color,
    Function(double) onChanged,
    bool isMobile,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(1, 1),
                      blurRadius: 2,
                      color: Colors.black,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: color,
                inactiveTrackColor: color.withOpacity(0.3),
                thumbColor: Colors.white,
                overlayColor: color.withOpacity(0.2),
                trackHeight: isMobile ? 6 : 8,
                thumbShape: RoundSliderThumbShape(
                  enabledThumbRadius: isMobile ? 10 : 12,
                ),
              ),
              child: Slider(
                value: value,
                min: 0,
                max: 255,
                divisions: 255,
                onChanged: onChanged,
              ),
            ),
          ),
          Container(
            width: 45,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1a1a1a),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: Text(
              value.round().toString(),
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 10 : 12,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedHexInput(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            'Hex Code',
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 14 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: isMobile ? 180 : 220,
            child: TextField(
              controller: _hexController,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '#FFFFFF',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.tag, color: Color(0xFFFF6B35)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFFFF6B35),
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                filled: true,
                fillColor: const Color(0xFF1a1a1a),
              ),
              onChanged: _onHexChanged,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[#0-9A-Fa-f]')),
                LengthLimitingTextInputFormatter(7),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedOpacitySlider(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2a2a2a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Opacity',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${(_currentColor.alpha / 255.0 * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: const DecorationImage(
                    image: AssetImage(
                      'assets/images/checkered_bg.png',
                    ), // You'd need this asset
                    repeat: ImageRepeat.repeat,
                  ),
                ),
              ),
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: _currentColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white, width: 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFFFF6B35),
              inactiveTrackColor: Colors.grey,
              thumbColor: Colors.white,
              overlayColor: const Color(0xFFFF6B35).withOpacity(0.2),
              trackHeight: isMobile ? 6 : 8,
              thumbShape: RoundSliderThumbShape(
                enabledThumbRadius: isMobile ? 10 : 12,
              ),
            ),
            child: Slider(
              value: _currentColor.alpha / 255.0,
              onChanged: (value) => _updateColor(
                Color.fromARGB(
                  (value * 255).round(),
                  _currentColor.red,
                  _currentColor.green,
                  _currentColor.blue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onHuePan(DragUpdateDetails details) {
    final center = Offset(140, 140); // Adjust based on widget size
    final localPosition = details.localPosition;
    final angle = math.atan2(
      localPosition.dy - center.dy,
      localPosition.dx - center.dx,
    );
    final hue = (angle * 180 / math.pi + 360) % 360;

    _updateColor(
      HSVColor.fromAHSV(
        1.0,
        hue,
        _hsvColor.saturation,
        _hsvColor.value,
      ).toColor(),
    );
  }

  void _onHueTap(TapDownDetails details) {
    _onHuePan(
      DragUpdateDetails(
        localPosition: details.localPosition,
        delta: Offset.zero,
        primaryDelta: 0,
        globalPosition: details.globalPosition,
      ),
    );
  }

  Widget _buildRGBSliders(bool isMobile) {
    return Column(
      children: [
        Text(
          'RGB Values',
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        _buildColorSlider(
          'R',
          _currentColor.red.toDouble(),
          Colors.red,
          (value) => _updateColor(
            Color.fromARGB(
              _currentColor.alpha,
              value.round(),
              _currentColor.green,
              _currentColor.blue,
            ),
          ),
          isMobile,
        ),
        _buildColorSlider(
          'G',
          _currentColor.green.toDouble(),
          Colors.green,
          (value) => _updateColor(
            Color.fromARGB(
              _currentColor.alpha,
              _currentColor.red,
              value.round(),
              _currentColor.blue,
            ),
          ),
          isMobile,
        ),
        _buildColorSlider(
          'B',
          _currentColor.blue.toDouble(),
          Colors.blue,
          (value) => _updateColor(
            Color.fromARGB(
              _currentColor.alpha,
              _currentColor.red,
              _currentColor.green,
              value.round(),
            ),
          ),
          isMobile,
        ),
      ],
    );
  }

  Widget _buildColorSlider(
    String label,
    double value,
    Color color,
    Function(double) onChanged,
    bool isMobile,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: color,
                inactiveTrackColor: color.withOpacity(0.3),
                thumbColor: Colors.white,
                overlayColor: color.withOpacity(0.2),
                trackHeight: isMobile ? 4 : 6,
                thumbShape: RoundSliderThumbShape(
                  enabledThumbRadius: isMobile ? 8 : 10,
                ),
              ),
              child: Slider(
                value: value,
                min: 0,
                max: 255,
                divisions: 255,
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 35,
            child: Text(
              value.round().toString(),
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 10 : 12,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHexInput(bool isMobile) {
    return Column(
      children: [
        Text(
          'Hex Code',
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: isMobile ? 150 : 200,
          child: TextField(
            controller: _hexController,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: '#FFFFFF',
              hintStyle: const TextStyle(color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFFF6B35)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            onChanged: _onHexChanged,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[#0-9A-Fa-f]')),
              LengthLimitingTextInputFormatter(7),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOpacitySlider(bool isMobile) {
    return Column(
      children: [
        Text(
          'Opacity',
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: 28),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFFFF6B35),
                  inactiveTrackColor: Colors.grey,
                  thumbColor: Colors.white,
                  overlayColor: const Color(0xFFFF6B35).withOpacity(0.2),
                  trackHeight: isMobile ? 4 : 6,
                  thumbShape: RoundSliderThumbShape(
                    enabledThumbRadius: isMobile ? 8 : 10,
                  ),
                ),
                child: Slider(
                  value: _currentColor.alpha / 255.0,
                  onChanged: (value) => _updateColor(
                    Color.fromARGB(
                      (value * 255).round(),
                      _currentColor.red,
                      _currentColor.green,
                      _currentColor.blue,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 35,
              child: Text(
                '${(_currentColor.alpha / 255.0 * 100).round()}%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 10 : 12,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPalettes(bool isMobile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPaletteSection('Basic Colors', _getBasicColors(), isMobile),
          _buildPaletteSection(
            'Material Colors',
            _getMaterialColors(),
            isMobile,
          ),
          _buildPaletteSection('Warm Palette', _getWarmColors(), isMobile),
          _buildPaletteSection('Cool Palette', _getCoolColors(), isMobile),
          _buildPaletteSection('Neon Palette', _getNeonColors(), isMobile),
          _buildPaletteSection('Pastel Palette', _getPastelColors(), isMobile),
          _buildPaletteSection('Dark Palette', _getDarkColors(), isMobile),
        ],
      ),
    );
  }

  Widget _buildPaletteSection(String title, List<Color> colors, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: isMobile ? 6 : 8,
          runSpacing: isMobile ? 6 : 8,
          children: colors
              .map(
                (color) => GestureDetector(
                  onTap: () => _updateColor(color),
                  child: Container(
                    width: isMobile ? 35 : 40,
                    height: isMobile ? 35 : 40,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _currentColor == color
                            ? const Color(0xFFFF6B35)
                            : Colors.white,
                        width: _currentColor == color ? 3 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildGradientBuilder(bool isMobile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'Gradient Builder',
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: isMobile ? 60 : 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_gradientStart, _gradientEnd],
                stops: [0.0, _gradientStops],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'Start:',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 12 : 14,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showQuickColorPicker(_gradientStart, (color) {
                  setState(() => _gradientStart = color);
                }),
                child: Container(
                  width: isMobile ? 30 : 35,
                  height: isMobile ? 30 : 35,
                  decoration: BoxDecoration(
                    color: _gradientStart,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'End:',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 12 : 14,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showQuickColorPicker(_gradientEnd, (color) {
                  setState(() => _gradientEnd = color);
                }),
                child: Container(
                  width: isMobile ? 30 : 35,
                  height: isMobile ? 30 : 35,
                  decoration: BoxDecoration(
                    color: _gradientEnd,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Color Stop Position',
            style: TextStyle(color: Colors.white, fontSize: isMobile ? 12 : 14),
          ),
          Slider(
            value: _gradientStops,
            onChanged: (value) => setState(() => _gradientStops = value),
            activeColor: const Color(0xFFFF6B35),
            inactiveColor: Colors.grey,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final color = Color.lerp(_gradientStart, _gradientEnd, 0.5)!;
              _updateColor(color);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B35),
              foregroundColor: Colors.white,
            ),
            child: const Text('Apply Gradient Color'),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentColors(bool isMobile) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Recent Colors',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _recentColors.clear()),
                child: const Text(
                  'Clear',
                  style: TextStyle(color: Color(0xFFFF6B35)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile ? 6 : 8,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _recentColors.length,
              itemBuilder: (context, index) {
                final color = _recentColors[index];
                return GestureDetector(
                  onTap: () => _updateColor(color),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _currentColor == color
                            ? const Color(0xFFFF6B35)
                            : Colors.white,
                        width: _currentColor == color ? 3 : 1,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showQuickColorPicker(
    Color initialColor,
    Function(Color) onColorChanged,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: const Text(
          'Select Color',
          style: TextStyle(color: Colors.white),
        ),
        content: SizedBox(
          width: 300,
          height: 300,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _getBasicColors()
                .map(
                  (color) => GestureDetector(
                    onTap: () {
                      onColorChanged(color);
                      Get.back();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  void _onSaturationValuePan(DragUpdateDetails details) {
    final size = 150.0; // Size of the saturation/value square
    final localPosition = details.localPosition;
    final saturation = (localPosition.dx / size).clamp(0.0, 1.0);
    final value = 1.0 - (localPosition.dy / size).clamp(0.0, 1.0);

    _updateColor(
      HSVColor.fromAHSV(1.0, _hsvColor.hue, saturation, value).toColor(),
    );
  }

  void _onSaturationValueTap(TapDownDetails details) {
    _onSaturationValuePan(
      DragUpdateDetails(
        localPosition: details.localPosition,
        delta: Offset.zero,
        primaryDelta: 0,
        globalPosition: details.globalPosition,
      ),
    );
  }

  List<Color> _getBasicColors() => [
        Colors.red,
        Colors.pink,
        Colors.purple,
        Colors.deepPurple,
        Colors.indigo,
        Colors.blue,
        Colors.lightBlue,
        Colors.cyan,
        Colors.teal,
        Colors.green,
        Colors.lightGreen,
        Colors.lime,
        Colors.yellow,
        Colors.amber,
        Colors.orange,
        Colors.deepOrange,
        Colors.brown,
        Colors.grey,
        Colors.blueGrey,
        Colors.black,
        Colors.white,
      ];

  List<Color> _getMaterialColors() => [
        Colors.red[500]!,
        Colors.pink[500]!,
        Colors.purple[500]!,
        Colors.deepPurple[500]!,
        Colors.indigo[500]!,
        Colors.blue[500]!,
        Colors.lightBlue[500]!,
        Colors.cyan[500]!,
        Colors.teal[500]!,
        Colors.green[500]!,
        Colors.lightGreen[500]!,
        Colors.lime[500]!,
        Colors.yellow[500]!,
        Colors.amber[500]!,
        Colors.orange[500]!,
        Colors.deepOrange[500]!,
      ];

  List<Color> _getWarmColors() => [
        const Color(0xFFFF6B35),
        const Color(0xFFFF8E53),
        const Color(0xFFFF6F61),
        const Color(0xFFFF7F50),
        const Color(0xFFFF4500),
        const Color(0xFFFF1493),
        const Color(0xFFDC143C),
        const Color(0xFFB22222),
        const Color(0xFF8B0000),
        const Color(0xFFFFD700),
        const Color(0xFFFFA500),
        const Color(0xFFFF8C00),
      ];

  List<Color> _getCoolColors() => [
        const Color(0xFF00CED1),
        const Color(0xFF20B2AA),
        const Color(0xFF48D1CC),
        const Color(0xFF40E0D0),
        const Color(0xFF00FFFF),
        const Color(0xFF87CEEB),
        const Color(0xFF4169E1),
        const Color(0xFF0000FF),
        const Color(0xFF4B0082),
        const Color(0xFF9400D3),
        const Color(0xFF8A2BE2),
        const Color(0xFF9932CC),
      ];

  List<Color> _getNeonColors() => [
        const Color(0xFF39FF14),
        const Color(0xFFFF073A),
        const Color(0xFF1B03A3),
        const Color(0xFFFF9F00),
        const Color(0xFFCCFF00),
        const Color(0xFF9D00FF),
        const Color(0xFF00FFFF),
        const Color(0xFFFF006E),
        const Color(0xFF8FFF00),
        const Color(0xFFFF7F00),
        const Color(0xFF00FF7F),
        const Color(0xFFFF00FF),
      ];

  List<Color> _getPastelColors() => [
        const Color(0xFFFFB3BA),
        const Color(0xFFFFDFBA),
        const Color(0xFFFFFFBA),
        const Color(0xFFBAFFC9),
        const Color(0xFFBAE1FF),
        const Color(0xFFF0BAFF),
        const Color(0xFFFFBAE1),
        const Color(0xFFC9FFBA),
        const Color(0xFFE6E6FA),
        const Color(0xFFF5DEB3),
        const Color(0xFFDDA0DD),
        const Color(0xFFB0E0E6),
      ];

  List<Color> _getDarkColors() => [
        const Color(0xFF2C2C2C),
        const Color(0xFF404040),
        const Color(0xFF1A1A1A),
        const Color(0xFF333333),
        const Color(0xFF0D1117),
        const Color(0xFF161B22),
        const Color(0xFF21262D),
        const Color(0xFF30363D),
        const Color(0xFF8B949E),
        const Color(0xFF6E7681),
        const Color(0xFF484F58),
        const Color(0xFF21262D),
      ];
}

class HueRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final innerRadius = radius * 0.7;

    final paint = Paint()
      ..strokeWidth = radius - innerRadius
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 360; i++) {
      paint.color = HSVColor.fromAHSV(1.0, i.toDouble(), 1.0, 1.0).toColor();
      final startAngle = (i - 1) * math.pi / 180;
      final sweepAngle = 2 * math.pi / 180;
      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: innerRadius + (radius - innerRadius) / 2,
        ),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SaturationValuePointerPainter extends CustomPainter {
  final double saturation;
  final double value;

  SaturationValuePointerPainter(this.saturation, this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final x = saturation * size.width;
    final y = (1 - value) * size.height;

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(Offset(x, y), 8, paint);

    paint.color = Colors.black;
    canvas.drawCircle(Offset(x, y), 6, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

Future<Color?> showUniversalColorPicker({
  required BuildContext context,
  required Color initialColor,
  String title = 'Select Color',
  bool showRecentColors = true,
  bool showGradientBuilder = false,
  bool showPalettes = true,
  bool isFullscreen = false,
}) async {
  if (isFullscreen) {
    return await Get.to(
      () => UniversalColorPicker(
        initialColor: initialColor,
        onColorChanged: (color) {},
        title: title,
        showRecentColors: showRecentColors,
        showGradientBuilder: showGradientBuilder,
        showPalettes: showPalettes,
        isFullscreen: true,
      ),
    );
  } else {
    return await Get.bottomSheet<Color>(
      UniversalColorPicker(
        initialColor: initialColor,
        onColorChanged: (color) {},
        title: title,
        showRecentColors: showRecentColors,
        showGradientBuilder: showGradientBuilder,
        showPalettes: showPalettes,
        isFullscreen: false,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class EnhancedHueRingPainter extends CustomPainter {
  final double currentHue;

  EnhancedHueRingPainter(this.currentHue);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final innerRadius = radius * 0.75;

    final paint = Paint()
      ..strokeWidth = radius - innerRadius
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 360; i++) {
      paint.color = HSVColor.fromAHSV(1.0, i.toDouble(), 1.0, 1.0).toColor();
      final startAngle = (i - 1) * math.pi / 180;
      final sweepAngle = 2 * math.pi / 180;
      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: innerRadius + (radius - innerRadius) / 2,
        ),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }

    final hueAngle = currentHue * math.pi / 180;
    final indicatorRadius = innerRadius + (radius - innerRadius) / 2;
    final indicatorPos = Offset(
      center.dx + math.cos(hueAngle) * indicatorRadius,
      center.dy + math.sin(hueAngle) * indicatorRadius,
    );

    paint
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(indicatorPos, 8, paint);

    paint.color = Colors.black;
    canvas.drawCircle(indicatorPos, 6, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class EnhancedSaturationValuePointerPainter extends CustomPainter {
  final double saturation;
  final double value;

  EnhancedSaturationValuePointerPainter(this.saturation, this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final x = saturation * size.width;
    final y = (1 - value) * size.height;

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(Offset(x, y), 10, paint);

    paint
      ..color = Colors.black
      ..strokeWidth = 1;
    canvas.drawCircle(Offset(x, y), 8, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
