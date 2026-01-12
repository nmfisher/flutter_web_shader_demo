import 'package:web/web.dart';

/// Extension for getting shader/program parameters.
extension WebGLRenderingContextInfoExtension on WebGLRenderingContext {
  bool getShaderCompileStatus(WebGLShader shader) {
    final result = getShaderParameter(shader, WebGLRenderingContext.COMPILE_STATUS);
    return result == true;
  }

  bool getProgramLinkStatus(WebGLProgram program) {
    final result = getProgramParameter(program, WebGLRenderingContext.LINK_STATUS);
    return result == true;
  }
}

// Re-export commonly used types for convenience
typedef Shader = WebGLShader;
typedef Program = WebGLProgram;
typedef Buffer = WebGLBuffer;
typedef Texture = WebGLTexture;
