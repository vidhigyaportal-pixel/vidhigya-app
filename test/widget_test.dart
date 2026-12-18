import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vidhigya/core/config/brand_config.dart';
import 'package:vidhigya/core/widgets/brand_wordmark.dart';

void main() {
  testWidgets('brand wordmark shows the Vidhigya logo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BrandWordmark())),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      BrandWordmark.assetPath,
    );
    expect(image.semanticLabel, BrandConfig.appName);
    expect(BrandConfig.appName, 'Vidhigya');
  });
}
