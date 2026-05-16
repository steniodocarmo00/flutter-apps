import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'dart:math' as math;

class ImageProcessingService {
  static Future<Uint8List> toGrayscale(Uint8List imageBytes) async {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) throw Exception('Falha ao decodificar imagem');
    final gray = img.grayscale(decoded);
    return Uint8List.fromList(img.encodePng(gray));
  }

  static Future<Uint8List> applySobel(Uint8List imageBytes, {int threshold = 30}) async {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) throw Exception('Falha ao decodificar imagem');

    final gray = img.grayscale(decoded);
    final width = gray.width;
    final height = gray.height;

    final output = img.Image(width: width, height: height);

    for (var y = 1; y < height - 1; y++) {
      for (var x = 1; x < width - 1; x++) {
        final p00 = gray.getPixel(x - 1, y - 1).r.toInt();
        final p10 = gray.getPixel(x, y - 1).r.toInt();
        final p20 = gray.getPixel(x + 1, y - 1).r.toInt();
        final p01 = gray.getPixel(x - 1, y).r.toInt();
        final p21 = gray.getPixel(x + 1, y).r.toInt();
        final p02 = gray.getPixel(x - 1, y + 1).r.toInt();
        final p12 = gray.getPixel(x, y + 1).r.toInt();
        final p22 = gray.getPixel(x + 1, y + 1).r.toInt();

        final gx = -p00 + p20 - 2 * p01 + 2 * p21 - p02 + p22;
        final gy = -p00 - 2 * p10 - p20 + p02 + 2 * p12 + p22;

        final magnitude = math.sqrt(gx * gx + gy * gy).clamp(0, 255).toInt();
        final edge = magnitude >= threshold ? 255 : 0;

        output.setPixelRgba(x, y, edge, edge, edge, 255);
      }
    }

    return Uint8List.fromList(img.encodePng(output));
  }

  static Future<Uint8List> applyThreshold(Uint8List imageBytes, int threshold) async {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) throw Exception('Falha ao decodificar imagem');

    final gray = img.grayscale(decoded);
    final width = gray.width;
    final height = gray.height;

    final output = img.Image(width: width, height: height);

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final pixel = gray.getPixel(x, y);
        final value = pixel.r.toInt();
        final binary = value >= threshold ? 255 : 0;
        output.setPixelRgba(x, y, binary, binary, binary, 255);
      }
    }

    return Uint8List.fromList(img.encodePng(output));
  }
}
