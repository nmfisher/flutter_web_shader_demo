import 'dart:js_interop';
import 'dart:typed_data' as td;

import 'package:web/web.dart';

import 'shader_compiler.dart';
import 'shader_program.dart';

/// Default vertex shader for full-screen quad rendering.
const String defaultVertexShader = '''
attribute vec2 a_position;
varying vec2 v_uv;

void main() {
  v_uv = a_position * 0.5 + 0.5;
  gl_Position = vec4(a_position, 0.0, 1.0);
}
''';

/// Renders a full-screen quad with a fragment shader.
class FullScreenQuad {
  FullScreenQuad(this._gl, this._program)
      : _positionLocation = _program.getAttribLocation('a_position') ?? 0 {
    _setupBuffers();
  }

  final WebGLRenderingContext _gl;
  final ShaderProgram _program;
  final int _positionLocation;

  late final WebGLBuffer _buffer;

  /// Returns the shader program for this quad.
  ShaderProgram get program => _program;

  void _setupBuffers() {
    _buffer = _gl.createBuffer()!;
    _gl.bindBuffer(WebGLRenderingContext.ARRAY_BUFFER, _buffer);

    // Full-screen triangle strip (covers entire viewport)
    // Use Dart Float32List and convert to JS
    final vertices = td.Float32List(8);
    vertices[0] = -1.0; // bottom-left x
    vertices[1] = -1.0; // bottom-left y
    vertices[2] = 1.0; // bottom-right x
    vertices[3] = -1.0; // bottom-right y
    vertices[4] = -1.0; // top-left x
    vertices[5] = 1.0; // top-left y
    vertices[6] = 1.0; // top-right x
    vertices[7] = 1.0; // top-right y

    // Create a JS view from the Dart buffer
    final buffer = vertices.buffer.toJS;
    final data = JSFloat32Array(buffer, vertices.offsetInBytes, vertices.length);

    _gl.bufferData(
      WebGLRenderingContext.ARRAY_BUFFER,
      data,
      WebGLRenderingContext.STATIC_DRAW,
    );
  }

  /// Renders the full-screen quad.
  void render() {
    _program.use();

    _gl.bindBuffer(WebGLRenderingContext.ARRAY_BUFFER, _buffer);
    _gl.enableVertexAttribArray(_positionLocation);
    _gl.vertexAttribPointer(
      _positionLocation,
      2,
      WebGLRenderingContext.FLOAT,
      false,
      0,
      0,
    );

    _gl.drawArrays(WebGLRenderingContext.TRIANGLE_STRIP, 0, 4);
  }

  /// Disposes GPU resources.
  void dispose() {
    _gl.deleteBuffer(_buffer);
  }
}

/// JS Float32Array constructor for creating typed arrays from Dart buffers.
@JS('Float32Array')
extension type JSFloat32Array._(JSObject _) implements JSObject {
  external JSFloat32Array(JSArrayBuffer buffer, [int byteOffset, int length]);
}

/// Factory for creating full-screen quads from fragment shader source.
class FullScreenQuadFactory {
  FullScreenQuadFactory(this._gl);

  final WebGLRenderingContext _gl;
  ShaderCompiler? _compiler;

  ShaderCompiler get compiler => _compiler ??= ShaderCompiler(_gl);

  /// Creates a full-screen quad from fragment shader source.
  FullScreenQuad? createFromFragmentShader(String fragmentSource) {
    final result = compiler.compileProgram(
      vertexSource: defaultVertexShader,
      fragmentSource: fragmentSource,
    );

    if (!result.success) {
      print('Shader compilation failed: ${result.errorMessage}');
      return null;
    }

    final program = ShaderProgram(_gl, result.program!);
    return FullScreenQuad(_gl, program);
  }
}
