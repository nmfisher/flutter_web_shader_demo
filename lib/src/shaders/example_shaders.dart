/// Collection of example fragment shaders for the demo.
library;

/// A simple gradient shader with time-based animation.
const String gradientShader = '''
precision mediump float;

uniform float u_time;
uniform vec2 u_resolution;

void main() {
  vec2 uv = gl_FragCoord.xy / u_resolution;

  vec3 color = 0.5 + 0.5 * cos(u_time + uv.xyx + vec3(0, 2, 4));

  gl_FragColor = vec4(color, 1.0);
}
''';

/// A plasma/wave shader effect.
const String plasmaShader = '''
precision mediump float;

uniform float u_time;
uniform vec2 u_resolution;

void main() {
  vec2 uv = (gl_FragCoord.xy * 2.0 - u_resolution) / min(u_resolution.x, u_resolution.y);

  float d = length(uv);
  vec3 color = vec3(0.0);

  for (float i = 0.0; i < 3.0; i++) {
    uv.x += 0.3 / d * sin(d * 10.0 + u_time + i * 1.5);
    uv.y += 0.3 / d * cos(d * 10.0 + u_time + i * 1.5);
  }

  color.r = 0.1 / abs(sin(uv.x + uv.y) + 0.1) * 0.1;
  color.g = 0.1 / abs(sin(uv.x + uv.y + 2.0) + 0.1) * 0.1;
  color.b = 0.1 / abs(sin(uv.x + uv.y + 4.0) + 0.1) * 0.1;

  gl_FragColor = vec4(color, 1.0);
}
''';

/// A glitch/distortion effect shader.
const String glitchShader = '''
precision mediump float;

uniform float u_time;
uniform vec2 u_resolution;
uniform float u_intensity;

float random(vec2 st) {
  return fract(sin(dot(st.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

void main() {
  vec2 uv = gl_FragCoord.xy / u_resolution;

  // Time-based glitch trigger
  float glitch = step(0.95, random(vec2(floor(u_time * 5.0), 0.0)));

  // Scanlines
  float scanline = sin(uv.y * 200.0) * 0.04;

  // Base gradient color (since we don't have a texture)
  vec3 color = 0.5 + 0.5 * cos(u_time + uv.xyx + vec3(0, 2, 4));

  // Apply glitch offset to the gradient
  if (glitch > 0.5) {
    float slice = floor(uv.y * 20.0);
    float offset = (random(vec2(slice, floor(u_time * 10.0))) - 0.5) * u_intensity * 0.2;
    color = 0.5 + 0.5 * cos(u_time + vec2(uv.x + offset, uv.y).xyx + vec3(0, 2, 4));
  }

  color += scanline;

  gl_FragColor = vec4(color, 1.0);
}
''';

/// A classic mandelbrot fractal shader.
const String mandelbrotShader = '''
precision mediump float;

uniform float u_time;
uniform vec2 u_resolution;
uniform float u_zoom;

void main() {
  vec2 uv = (gl_FragCoord.xy - 0.5 * u_resolution.xy) / u_resolution.y;

  vec2 c = uv * (3.0 / u_zoom) - vec2(0.5, 0.0);
  c.x += sin(u_time * 0.1) * 0.1;
  c.y += cos(u_time * 0.1) * 0.05;

  vec2 z = vec2(0.0);
  float iterations = 0.0;
  float maxIterations = 100.0;

  for (float i = 0.0; i < 100.0; i++) {
    z = vec2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + c;
    if (length(z) > 2.0) break;
    iterations++;
  }

  float t = iterations / maxIterations;
  vec3 color = vec3(t);
  color = mix(vec3(0.0), vec3(1.0), sqrt(t));
  color = mix(color, vec3(0.0, 0.5, 1.0), sin(t * 10.0) * 0.5 + 0.5);

  gl_FragColor = vec4(color, 1.0);
}
''';

/// All available example shaders.
class ExampleShaders {
  static const Map<String, ShaderDefinition> all = {
    'gradient': ShaderDefinition(
      name: 'Gradient',
      description: 'Simple animated color gradient',
      source: gradientShader,
      uniforms: {'u_time': true, 'u_resolution': true},
    ),
    'plasma': ShaderDefinition(
      name: 'Plasma',
      description: 'Plasma wave effect',
      source: plasmaShader,
      uniforms: {'u_time': true, 'u_resolution': true},
    ),
    'glitch': ShaderDefinition(
      name: 'Glitch',
      description: 'Digital glitch/distortion effect',
      source: glitchShader,
      uniforms: {'u_time': true, 'u_resolution': true, 'u_intensity': true},
    ),
    'mandelbrot': ShaderDefinition(
      name: 'Mandelbrot',
      description: 'Classic fractal visualization',
      source: mandelbrotShader,
      uniforms: {'u_time': true, 'u_resolution': true, 'u_zoom': true},
    ),
  };
}

/// Definition of a shader including metadata.
class ShaderDefinition {
  const ShaderDefinition({
    required this.name,
    required this.description,
    required this.source,
    required this.uniforms,
  });

  final String name;
  final String description;
  final String source;
  final Map<String, bool> uniforms;
}
