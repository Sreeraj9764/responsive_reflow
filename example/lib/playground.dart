import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:responsive_reflow/responsive_reflow.dart';

import 'main.dart' show ExampleApp;

void main() => runApp(const ReflowPlayground());

enum _Preset {
  phone('Phone', Icons.phone_android, 390),
  tablet('Tablet', Icons.tablet_mac, 768),
  foldable('Foldable', Icons.book_outlined, 1024),
  desktop('Desktop', Icons.desktop_windows_outlined, 1200);

  const _Preset(this.label, this.icon, this.width);

  final String label;
  final IconData icon;
  final double width;
}

class ReflowPlayground extends StatelessWidget {
  const ReflowPlayground({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Reflow playground',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF63DED1),
        brightness: Brightness.dark,
      ),
      home: _Playground(
        initialPreset: MediaQuery.sizeOf(context).width < 600
            ? _Preset.phone
            : _Preset.desktop,
      ),
    );
  }
}

class _Playground extends StatefulWidget {
  const _Playground({required this.initialPreset});

  final _Preset initialPreset;

  @override
  State<_Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<_Playground> {
  late _Preset? _preset = widget.initialPreset;
  late double _width = widget.initialPreset.width;

  @override
  Widget build(BuildContext context) {
    final showLabels = MediaQuery.sizeOf(context).width >= 620 &&
        MediaQuery.textScalerOf(context).scale(14) <= 16;
    final breakpoint = ReflowBreakpoint.fromWidth(_width);
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 24,
              runSpacing: 8,
              children: [
                Text('Reflow',
                    style: Theme.of(context).textTheme.headlineSmall),
                SegmentedButton<_Preset>(
                  showSelectedIcon: false,
                  emptySelectionAllowed: true,
                  segments: [
                    for (final preset in _Preset.values)
                      ButtonSegment(
                        value: preset,
                        icon: Icon(preset.icon),
                        label: showLabels ? Text(preset.label) : null,
                        tooltip: preset.label,
                      ),
                  ],
                  selected: {if (_preset != null) _preset!},
                  onSelectionChanged: (selection) {
                    if (selection.isEmpty) return;
                    setState(() {
                      _preset = selection.single;
                      _width = selection.single.width;
                    });
                  },
                ),
              ],
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Row(
                children: [
                  Expanded(
                    child: Slider(
                      min: 320,
                      max: 1680,
                      value: _width,
                      semanticFormatterCallback: (width) =>
                          '${width.round()} px',
                      onChanged: (width) => setState(() {
                        _preset = null;
                        _width = width.roundToDouble();
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 135,
                    child: Text('${_width.round()} px · ${breakpoint.name}'),
                  ),
                ],
              ),
            ),
            Expanded(child: Center(child: _buildPreview(context))),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final size = Size(_width, 680);
    final media = MediaQuery.of(context).copyWith(
      size: size,
      displayFeatures: [
        if (_preset == _Preset.foldable)
          DisplayFeature(
            bounds: Rect.fromLTWH(_width / 2 - 8, 0, 16, size.height),
            type: DisplayFeatureType.hinge,
            state: DisplayFeatureState.postureFlat,
          ),
      ],
    );

    // Lay out at the requested width before fitting the preview into the
    // browser. Routes and dialogs stay inside the simulated window too.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox.fromSize(
        size: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: MediaQuery(
            data: media,
            child: const ExampleApp(animateTransitions: false),
          ),
        ),
      ),
    );
  }
}
