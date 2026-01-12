import 'package:web/web.dart';

import 'webgl_1_0.dart';

/// Result of a shader compilation operation.
class ShaderCompileResult {
  const ShaderCompileResult({
    required this.success,
    this.shader,
    this.errorMessage,
  });

  factory ShaderCompileResult.success(WebGLShader shader) {
    return ShaderCompileResult(success: true, shader: shader);
  }

  factory ShaderCompileResult.failure(String errorMessage) {
    return ShaderCompileResult(success: false, errorMessage: errorMessage);
  }

  final bool success;
  final WebGLShader? shader;
  final String? errorMessage;
}

/// Result of a program link operation.
class ProgramLinkResult {
  const ProgramLinkResult({
    required this.success,
    this.program,
    this.errorMessage,
  });

  factory ProgramLinkResult.success(WebGLProgram program) {
    return ProgramLinkResult(success: true, program: program);
  }

  factory ProgramLinkResult.failure(String errorMessage) {
    return ProgramLinkResult(success: false, errorMessage: errorMessage);
  }

  final bool success;
  final WebGLProgram? program;
  final String? errorMessage;
}

/// Compiles GLSL shaders at runtime for WebGL.
class ShaderCompiler {
  ShaderCompiler(this._gl);

  final WebGLRenderingContext _gl;

  /// Compiles a fragment shader from GLSL source code.
  ShaderCompileResult compileFragmentShader(String source) {
    final shader = _gl.createShader(WebGLRenderingContext.FRAGMENT_SHADER);
    if (shader == null) {
      return ShaderCompileResult.failure('Failed to create fragment shader');
    }

    _gl.shaderSource(shader, source);
    _gl.compileShader(shader);

    if (!_gl.getShaderCompileStatus(shader)) {
      final infoLog = _gl.getShaderInfoLog(shader);
      _gl.deleteShader(shader);
      return ShaderCompileResult.failure(
        'Fragment shader compilation failed: $infoLog',
      );
    }

    return ShaderCompileResult.success(shader);
  }

  /// Compiles a vertex shader from GLSL source code.
  ShaderCompileResult compileVertexShader(String source) {
    final shader = _gl.createShader(WebGLRenderingContext.VERTEX_SHADER);
    if (shader == null) {
      return ShaderCompileResult.failure('Failed to create vertex shader');
    }

    _gl.shaderSource(shader, source);
    _gl.compileShader(shader);

    if (!_gl.getShaderCompileStatus(shader)) {
      final infoLog = _gl.getShaderInfoLog(shader);
      _gl.deleteShader(shader);
      return ShaderCompileResult.failure(
        'Vertex shader compilation failed: $infoLog',
      );
    }

    return ShaderCompileResult.success(shader);
  }

  /// Links a shader program from compiled vertex and fragment shaders.
  ProgramLinkResult linkProgram(WebGLShader vertexShader, WebGLShader fragmentShader) {
    final program = _gl.createProgram();
    if (program == null) {
      return ProgramLinkResult.failure('Failed to create program');
    }

    _gl.attachShader(program, vertexShader);
    _gl.attachShader(program, fragmentShader);
    _gl.linkProgram(program);

    if (!_gl.getProgramLinkStatus(program)) {
      final infoLog = _gl.getProgramInfoLog(program);
      _gl.deleteProgram(program);
      return ProgramLinkResult.failure('Program linking failed: $infoLog');
    }

    return ProgramLinkResult.success(program);
  }

  /// Compiles and links a complete shader program from GLSL source code.
  ProgramLinkResult compileProgram({
    required String vertexSource,
    required String fragmentSource,
  }) {
    final vertexResult = compileVertexShader(vertexSource);
    if (!vertexResult.success) {
      return ProgramLinkResult.failure(vertexResult.errorMessage ?? 'Unknown error');
    }

    final fragmentResult = compileFragmentShader(fragmentSource);
    if (!fragmentResult.success) {
      _gl.deleteShader(vertexResult.shader!);
      return ProgramLinkResult.failure(
        fragmentResult.errorMessage ?? 'Unknown error',
      );
    }

    final linkResult = linkProgram(
      vertexResult.shader!,
      fragmentResult.shader!,
    );

    // Clean up individual shaders after linking
    _gl.deleteShader(vertexResult.shader!);
    _gl.deleteShader(fragmentResult.shader!);

    return linkResult;
  }
}
