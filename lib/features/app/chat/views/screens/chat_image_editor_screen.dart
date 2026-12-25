import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import '../../chat.dart';

enum _EditorMode { transform, draw, text }

class ChatImageEditorScreen extends StatefulWidget {
  const ChatImageEditorScreen({super.key, required this.asset});

  final CustomAssetModel asset;

  @override
  State<ChatImageEditorScreen> createState() => _ChatImageEditorScreenState();
}

class _ChatImageEditorScreenState extends State<ChatImageEditorScreen> {
  final GlobalKey _captureKey = GlobalKey();
  final TransformationController _transformationController =
      TransformationController();

  final List<_EditorSnapshot> _history = [];
  final List<_DrawStroke> _strokes = [];
  final List<_TextOverlay> _texts = [];

  _DrawStroke? _activeStroke;
  _EditorMode _mode = _EditorMode.transform;
  Color _drawColor = Colors.white;
  double _drawWidth = 5;
  double? _aspectRatio;
  int _quarterTurns = 0;
  bool _isSaving = false;
  File? _sourceFile;
  Object? _sourceError;

  double get _originalAspectRatio {
    final width = widget.asset.assetEntity.width;
    final height = widget.asset.assetEntity.height;
    if (width <= 0 || height <= 0) return 1;
    return width / height;
  }

  double get _canvasAspectRatio => _aspectRatio ?? _originalAspectRatio;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSourceImage());
  }

  Future<void> _loadSourceImage() async {
    try {
      final file =
          widget.asset.croppedFile ?? await widget.asset.assetEntity.file;
      if (file == null) throw StateError('The original photo is unavailable.');

      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await precacheImage(ResizeImage(FileImage(file), width: 2048), context);
      if (!mounted) return;

      setState(() => _sourceFile = file);
    } catch (error) {
      if (mounted) setState(() => _sourceError = error);
    }
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _rememberState() {
    _history.add(
      _EditorSnapshot(
        strokes: _strokes.map((stroke) => stroke.copy()).toList(),
        texts: _texts.map((text) => text.copy()).toList(),
        aspectRatio: _aspectRatio,
        quarterTurns: _quarterTurns,
        transformation: Matrix4.copy(_transformationController.value),
      ),
    );

    if (_history.length > 30) _history.removeAt(0);
  }

  void _undo() {
    if (_history.isEmpty) return;
    final snapshot = _history.removeLast();

    setState(() {
      _strokes
        ..clear()
        ..addAll(snapshot.strokes.map((stroke) => stroke.copy()));
      _texts
        ..clear()
        ..addAll(snapshot.texts.map((text) => text.copy()));
      _aspectRatio = snapshot.aspectRatio;
      _quarterTurns = snapshot.quarterTurns;
      _transformationController.value = Matrix4.copy(snapshot.transformation);
    });
  }

  void _setAspectRatio(double? value) {
    _rememberState();
    setState(() {
      _aspectRatio = value;
      _transformationController.value = Matrix4.identity();
    });
  }

  void _rotate() {
    _rememberState();
    final rotatedAspectRatio = 1 / _canvasAspectRatio;
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
      _aspectRatio = rotatedAspectRatio;
      _transformationController.value = Matrix4.identity();
    });
  }

  void _startStroke(DragStartDetails details, Size size) {
    _rememberState();
    final point = _normalize(details.localPosition, size);

    setState(() {
      _activeStroke = _DrawStroke(
        points: [point],
        color: _drawColor,
        width: _drawWidth,
      );
      _strokes.add(_activeStroke!);
    });
  }

  void _extendStroke(DragUpdateDetails details, Size size) {
    final stroke = _activeStroke;
    if (stroke == null) return;

    setState(() {
      stroke.points.add(_normalize(details.localPosition, size));
    });
  }

  void _endStroke(DragEndDetails details) {
    _activeStroke = null;
  }

  Offset _normalize(Offset point, Size size) {
    return Offset(
      (point.dx / size.width).clamp(0.0, 1.0),
      (point.dy / size.height).clamp(0.0, 1.0),
    );
  }

  Future<void> _addText() async {
    var draft = '';
    final value = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(LocaleKeys.addText.tr),
          content: TextFormField(
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: LocaleKeys.typeSomething.tr),
            onChanged: (value) => draft = value,
            onFieldSubmitted: (value) => Navigator.of(context).pop(value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(LocaleKeys.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(draft),
              child: const Text(LocaleKeys.add),
            ),
          ],
        );
      },
    );

    if (!mounted || value == null || value.trim().isEmpty) return;

    _rememberState();
    setState(() {
      _texts.add(
        _TextOverlay(
          id: DateTime.now().microsecondsSinceEpoch,
          text: value.trim(),
          position: const Offset(0.5, 0.5),
          color: _drawColor,
          fontSize: 28,
        ),
      );
      _mode = _EditorMode.text;
    });
  }

  Future<void> _editText(_TextOverlay item) async {
    var draft = item.text;
    final value = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(LocaleKeys.editText.tr),
          content: TextFormField(
            initialValue: item.text,
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            onChanged: (value) => draft = value,
            onFieldSubmitted: (value) => Navigator.of(context).pop(value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(LocaleKeys.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(draft),
              child: const Text(LocaleKeys.save),
            ),
          ],
        );
      },
    );

    if (!mounted || value == null || value.trim().isEmpty) return;
    _rememberState();
    setState(() => item.text = value.trim());
  }

  Future<void> _save() async {
    if (_isSaving || _sourceFile == null) return;
    setState(() => _isSaving = true);

    try {
      await WidgetsBinding.instance.endOfFrame;

      final boundary =
          _captureKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;

      final logicalWidth = boundary.size.width;
      final pixelRatio = (2048 / logicalWidth).clamp(1.0, 3.0);
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return;

      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/chat_edit_${DateTime.now().microsecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

      if (!mounted) return;
      Navigator.of(context).pop(widget.asset.copyWith(croppedFile: file));
    } catch (error) {
      // if (!mounted) return;
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Could not save edited photo: $error')),
      // );
      if (kDebugMode) {
        debugPrint('Could not save edited photo: $error');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          tooltip: LocaleKeys.cancel,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text(LocaleKeys.editPhoto),
        actions: [
          IconButton(
            tooltip: LocaleKeys.undo,
            onPressed: _history.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo_rounded),
          ),
          TextButton(
            onPressed: _isSaving || _sourceFile == null ? null : _save,
            child: _isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(LocaleKeys.done),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: _canvasAspectRatio,
                    child: ClipRect(
                      child: RepaintBoundary(
                        key: _captureKey,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final size = constraints.biggest;
                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(
                                  color: Colors.black,
                                  child: InteractiveViewer(
                                    transformationController:
                                        _transformationController,
                                    panEnabled: _mode == _EditorMode.transform,
                                    scaleEnabled:
                                        _mode == _EditorMode.transform,
                                    minScale: 1,
                                    maxScale: 5,
                                    boundaryMargin: const EdgeInsets.all(80),
                                    onInteractionStart: (_) => _rememberState(),
                                    onInteractionEnd: (_) => setState(() {}),
                                    child: RotatedBox(
                                      quarterTurns: _quarterTurns,
                                      child: _sourceFile != null
                                          ? Image.file(
                                              _sourceFile!,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              height: double.infinity,
                                              cacheWidth: 2048,
                                              filterQuality:
                                                  FilterQuality.medium,
                                            )
                                          : _sourceError != null
                                          ? Center(
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  24,
                                                ),
                                                child: Text(
                                                  LocaleKeys
                                                      .couldNotLoadThisPhoto
                                                      .tr,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: Colors.white
                                                        .withValues(alpha: 0.8),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                    ),
                                  ),
                                ),
                                IgnorePointer(
                                  child: CustomPaint(
                                    painter: _DrawingPainter(_strokes),
                                  ),
                                ),
                                ..._texts.map(
                                  (item) => _DraggableText(
                                    key: ValueKey(item.id),
                                    item: item,
                                    canvasSize: size,
                                    enabled: _mode == _EditorMode.text,
                                    onDragStart: _rememberState,
                                    onChanged: () => setState(() {}),
                                    onDoubleTap: () => _editText(item),
                                  ),
                                ),
                                if (_mode == _EditorMode.draw)
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onPanStart: (details) =>
                                        _startStroke(details, size),
                                    onPanUpdate: (details) =>
                                        _extendStroke(details, size),
                                    onPanEnd: _endStroke,
                                  ),
                                if (_mode == _EditorMode.transform &&
                                    !_isSaving)
                                  const IgnorePointer(
                                    child: CustomPaint(
                                      painter: _CropGridPainter(),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _buildModeControls(),
            ),
            _EditorToolbar(
              mode: _mode,
              onTransform: () => setState(() => _mode = _EditorMode.transform),
              onDraw: () => setState(() => _mode = _EditorMode.draw),
              onText: _addText,
              onRotate: _rotate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeControls() {
    switch (_mode) {
      case _EditorMode.transform:
        return _AspectRatioBar(
          key: const ValueKey('ratios'),
          selected: _aspectRatio,
          onSelected: _setAspectRatio,
        );
      case _EditorMode.draw:
        return _DrawingControls(
          key: const ValueKey('drawing'),
          color: _drawColor,
          width: _drawWidth,
          onColorChanged: (color) => setState(() => _drawColor = color),
          onWidthChanged: (width) => setState(() => _drawWidth = width),
        );
      case _EditorMode.text:
        return Padding(
          key: const ValueKey('text'),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            LocaleKeys.dragTextToMove.tr,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
          ),
        );
    }
  }
}

class _EditorToolbar extends StatelessWidget {
  const _EditorToolbar({
    required this.mode,
    required this.onTransform,
    required this.onDraw,
    required this.onText,
    required this.onRotate,
  });

  final _EditorMode mode;
  final VoidCallback onTransform;
  final VoidCallback onDraw;
  final VoidCallback onText;
  final VoidCallback onRotate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ToolButton(
            icon: Icons.crop_rounded,
            label: LocaleKeys.crop.tr,
            selected: mode == _EditorMode.transform,
            onTap: onTransform,
          ),
          _ToolButton(
            icon: Icons.rotate_90_degrees_ccw_rounded,
            label: LocaleKeys.rotate.tr,
            onTap: onRotate,
          ),
          _ToolButton(
            icon: Icons.draw_rounded,
            label: LocaleKeys.draw.tr,
            selected: mode == _EditorMode.draw,
            onTap: onDraw,
          ),
          _ToolButton(
            icon: Icons.title_rounded,
            label: LocaleKeys.text,
            selected: mode == _EditorMode.text,
            onTap: onText,
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Colors.white;
    return InkResponse(
      onTap: onTap,
      radius: 30,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(color: color, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _AspectRatioBar extends StatelessWidget {
  const _AspectRatioBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final double? selected;
  final ValueChanged<double?> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <(String, double?)>[
      ('Original', null),
      ('1:1', 1),
      ('4:5', 4 / 5),
      ('16:9', 16 / 9),
    ];

    return SizedBox(
      key: const ValueKey('ratio-bar'),
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected = option.$2 == selected;
          return ChoiceChip(
            selected: isSelected,
            label: Text(option.$1),
            onSelected: (_) => onSelected(option.$2),
          );
        },
      ),
    );
  }
}

class _DrawingControls extends StatelessWidget {
  const _DrawingControls({
    super.key,
    required this.color,
    required this.width,
    required this.onColorChanged,
    required this.onWidthChanged,
  });

  static const colors = [
    Colors.white,
    Color(0xFFFFD54F),
    Color(0xFFFF5252),
    Color(0xFF42A5F5),
    Color(0xFF66BB6A),
    Color(0xFFAB47BC),
    Colors.black,
  ];

  final Color color;
  final double width;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<double> onWidthChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Row(
        children: [
          const SizedBox(width: 12),
          ...colors.map(
            (item) => GestureDetector(
              onTap: () => onColorChanged(item),
              child: Container(
                width: 25,
                height: 25,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: item,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: item == color ? Colors.white : Colors.white38,
                    width: item == color ? 3 : 1,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Slider(
              min: 2,
              max: 14,
              value: width,
              onChanged: onWidthChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _DraggableText extends StatelessWidget {
  const _DraggableText({
    super.key,
    required this.item,
    required this.canvasSize,
    required this.enabled,
    required this.onDragStart,
    required this.onChanged,
    required this.onDoubleTap,
  });

  final _TextOverlay item;
  final Size canvasSize;
  final bool enabled;
  final VoidCallback onDragStart;
  final VoidCallback onChanged;
  final VoidCallback onDoubleTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: (item.position.dx * canvasSize.width) - 90,
      top: (item.position.dy * canvasSize.height) - 35,
      width: 180,
      child: GestureDetector(
        onPanStart: enabled ? (_) => onDragStart() : null,
        onPanUpdate: enabled
            ? (details) {
                item.position = Offset(
                  (item.position.dx + details.delta.dx / canvasSize.width)
                      .clamp(0.0, 1.0),
                  (item.position.dy + details.delta.dy / canvasSize.height)
                      .clamp(0.0, 1.0),
                );
                onChanged();
              }
            : null,
        onDoubleTap: enabled ? onDoubleTap : null,
        child: Text(
          item.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: item.color,
            fontSize: item.fontSize,
            fontWeight: FontWeight.w700,
            shadows: const [Shadow(color: Colors.black87, blurRadius: 4)],
          ),
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.strokes);

  final List<_DrawStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..isAntiAlias = true;
      final path = Path();
      final first = stroke.points.first;
      path.moveTo(first.dx * size.width, first.dy * size.height);

      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }

      if (stroke.points.length == 1) {
        canvas.drawCircle(
          Offset(first.dx * size.width, first.dy * size.height),
          stroke.width / 2,
          paint..style = PaintingStyle.fill,
        );
      } else {
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}

class _CropGridPainter extends CustomPainter {
  const _CropGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1;

    for (var index = 1; index < 3; index++) {
      final x = size.width * index / 3;
      final y = size.height * index / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DrawStroke {
  _DrawStroke({required this.points, required this.color, required this.width});

  final List<Offset> points;
  final Color color;
  final double width;

  _DrawStroke copy() => _DrawStroke(
    points: List<Offset>.from(points),
    color: color,
    width: width,
  );
}

class _TextOverlay {
  _TextOverlay({
    required this.id,
    required this.text,
    required this.position,
    required this.color,
    required this.fontSize,
  });

  final int id;
  String text;
  Offset position;
  final Color color;
  final double fontSize;

  _TextOverlay copy() => _TextOverlay(
    id: id,
    text: text,
    position: position,
    color: color,
    fontSize: fontSize,
  );
}

class _EditorSnapshot {
  const _EditorSnapshot({
    required this.strokes,
    required this.texts,
    required this.aspectRatio,
    required this.quarterTurns,
    required this.transformation,
  });

  final List<_DrawStroke> strokes;
  final List<_TextOverlay> texts;
  final double? aspectRatio;
  final int quarterTurns;
  final Matrix4 transformation;
}
