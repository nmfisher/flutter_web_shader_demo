import 'package:web/web.dart';

/// A compiled WebGL shader program with convenience methods for setting uniforms.
class ShaderProgram {
  ShaderProgram(this._gl, this._program);

  final WebGLRenderingContext _gl;
  final WebGLProgram _program;

  final Map<String, WebGLUniformLocation?> _uniformLocations = {};
  final Map<String, int> _attribLocations = {};

  /// Gets the location of a uniform variable.
  WebGLUniformLocation? getUniformLocation(String name) {
    return _uniformLocations[name] ??= _gl.getUniformLocation(_program, name);
  }

  /// Gets the location of an attribute variable.
  int? getAttribLocation(String name) {
    final loc = _attribLocations[name] ??= _gl.getAttribLocation(_program, name);
    return loc < 0 ? null : loc;
  }

  /// Sets a float uniform.
  void setUniform1f(String name, double value) {
    final location = getUniformLocation(name);
    _gl.uniform1f(location, value);
  }

  /// Sets a vec2 uniform.
  void setUniform2f(String name, double x, double y) {
    final location = getUniformLocation(name);
    _gl.uniform2f(location, x, y);
  }

  /// Sets a vec3 uniform.
  void setUniform3f(String name, double x, double y, double z) {
    final location = getUniformLocation(name);
    _gl.uniform3f(location, x, y, z);
  }

  /// Sets a vec4 uniform.
  void setUniform4f(String name, double x, double y, double z, double w) {
    final location = getUniformLocation(name);
    _gl.uniform4f(location, x, y, z, w);
  }

  /// Sets an integer uniform.
  void setUniform1i(String name, int value) {
    final location = getUniformLocation(name);
    _gl.uniform1i(location, value);
  }

  /// Binds this program for use.
  void use() {
    _gl.useProgram(_program);
  }

  /// Deletes this program and frees GPU resources.
  void dispose() {
    _gl.deleteProgram(_program);
  }
}
