import 'dart:async';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'src/shaders/example_shaders.dart';
import 'src/webgl/fullscreen_quad.dart';
import 'src/webgl/shader_program.dart';

/// Global reference to the canvas element created by the platform view factory.
web.HTMLCanvasElement? _canvasElement;

void main() {
  // Register the canvas factory
  ui_web.platformViewRegistry.registerViewFactory(
    'gl-canvas',
    (int viewId) {
      final canvas = web.HTMLCanvasElement()
        ..id = 'gl-canvas-$viewId'
        ..width = 800
        ..height = 600
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = 'none';
      _canvasElement = canvas;
      return canvas;
    },
  );

  runApp(const ShaderDemoApp());
}

class ShaderDemoApp extends StatelessWidget {
  const ShaderDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebGL Runtime Shader Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ShaderDemoPage(),
    );
  }
}

class ShaderDemoPage extends StatefulWidget {
  const ShaderDemoPage({super.key});

  @override
  State<ShaderDemoPage> createState() => _ShaderDemoPageState();
}

class _ShaderDemoPageState extends State<ShaderDemoPage> {
  web.WebGLRenderingContext? _gl;
  FullScreenQuad? _quad;
  FullScreenQuadFactory? _factory;
  ShaderProgram? _program;

  String _currentShaderKey = 'gradient';
  double _intensity = 0.5;
  double _zoom = 1.0;
  bool _isPlaying = true;
  double _time = 0.0;
  Timer? _animationTimer;

  final List<String> _errors = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initWebGL();
    });
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    _cleanup();
    super.dispose();
  }

  void _cleanup() {
    _quad?.dispose();
    _quad = null;
    _program?.dispose();
    _program = null;
  }

  void _initWebGL() {
    // Use the global canvas reference
    final canvasElement = _canvasElement;
    if (canvasElement == null) {
      _addError('Canvas element not found');
      return;
    }

    // Get WebGL context
    final gl = canvasElement.getContext('webgl');
    if (gl == null || gl is! web.WebGLRenderingContext) {
      _addError('WebGL not supported');
      return;
    }

    _gl = gl as web.WebGLRenderingContext;
    _factory = FullScreenQuadFactory(_gl!);

    _loadShader(_currentShaderKey);
    _startAnimation();
  }

  void _loadShader(String key) {
    if (_factory == null) return;

    _cleanup();

    final shader = ExampleShaders.all[key];
    if (shader == null) {
      _addError('Shader not found: $key');
      return;
    }

    final quad = _factory!.createFromFragmentShader(shader.source);
    if (quad == null) {
      _addError('Failed to compile shader: ${shader.name}');
      return;
    }

    setState(() {
      _quad = quad;
      _currentShaderKey = key;
      _errors.clear();
    });
  }

  void _startAnimation() {
    _animationTimer?.cancel();
    _animationTimer = Timer.periodic(
      const Duration(milliseconds: 16),
      _updateFrame,
    );
  }

  void _stopAnimation() {
    _animationTimer?.cancel();
  }

  void _updateFrame(Timer timer) {
    if (!_isPlaying || _gl == null || _quad == null) return;

    // Update time
    _time += 0.016;

    final canvas = _canvasElement;
    if (canvas == null) return;

    final width = canvas.width;
    final height = canvas.height;

    // Set viewport
    _gl!.viewport(0, 0, width, height);

    // Clear
    _gl!.clearColor(0, 0, 0, 1);
    _gl!.clear(web.WebGLRenderingContext.COLOR_BUFFER_BIT);

    // Get the program from the quad and update uniforms
    final program = _quad!.program;
    program.setUniform1f('u_time', _time);
    program.setUniform2f('u_resolution', width.toDouble(), height.toDouble());

    final shader = ExampleShaders.all[_currentShaderKey];
    if (shader?.uniforms['u_intensity'] == true) {
      program.setUniform1f('u_intensity', _intensity);
    }
    if (shader?.uniforms['u_zoom'] == true) {
      program.setUniform1f('u_zoom', _zoom);
    }

    // Render
    _quad!.render();

    // Trigger rebuild for time display
    if (mounted) {
      setState(() {});
    }
  }

  void _addError(String error) {
    setState(() {
      _errors.add(error);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('WebGL Runtime Shader Demo'),
      ),
      body: Row(
        children: [
          // Left panel - Controls
          SizedBox(
            width: 320,
            child: Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Shader Controls',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),

                    // Shader selector
                    const Text('Select Shader:'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _currentShaderKey,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: ExampleShaders.all.entries.map((entry) {
                        return DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          _loadShader(value);
                        }
                      },
                    ),
                    // Shader description
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        ExampleShaders.all[_currentShaderKey]?.description ?? '',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Playback controls
                    Row(
                      children: [
                        IconButton.filled(
                          onPressed: () {
                            setState(() {
                              _isPlaying = !_isPlaying;
                              if (_isPlaying) {
                                _startAnimation();
                              } else {
                                _stopAnimation();
                              }
                            });
                          },
                          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isPlaying ? 'Playing' : 'Paused',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Time: ${_time.toStringAsFixed(2)}s'),

                    const SizedBox(height: 24),

                    // Parameter controls
                    if (ExampleShaders.all[_currentShaderKey]?.uniforms['u_intensity'] == true) ...[
                      Text('Intensity: ${_intensity.toStringAsFixed(2)}'),
                      Slider(
                        value: _intensity,
                        min: 0.0,
                        max: 1.0,
                        onChanged: (value) {
                          setState(() => _intensity = value);
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (ExampleShaders.all[_currentShaderKey]?.uniforms['u_zoom'] == true) ...[
                      Text('Zoom: ${_zoom.toStringAsFixed(2)}'),
                      Slider(
                        value: _zoom,
                        min: 0.5,
                        max: 3.0,
                        onChanged: (value) {
                          setState(() => _zoom = value);
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    const Spacer(),

                    // Errors
                    if (_errors.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Errors:',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onErrorContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ..._errors.map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                e,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onErrorContainer,
                                ),
                              ),
                            )),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Right panel - Canvas
          Expanded(
            child: Center(
              child: SizedBox(
                width: 800,
                height: 600,
                child: Card(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: const HtmlElementView(viewType: 'gl-canvas'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
