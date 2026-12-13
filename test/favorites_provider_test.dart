import 'package:ai_model_guide/models/ai_model.dart';
import 'package:ai_model_guide/providers/app_providers.dart';
import 'package:ai_model_guide/providers/favorites_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('favorite toggle persists the full model JSON', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    const model = AiModel(
      id: 'owner/arabic-model',
      downloads: 100,
      likes: 5,
      tags: <String>['ar'],
      task: 'text-generation',
    );

    await container.read(favoritesProvider.notifier).toggle(model);

    expect(container.read(favoritesProvider), hasLength(1));
    expect(preferences.getString('favorite_models'), contains(model.id));

    await container.read(favoritesProvider.notifier).toggle(model);

    expect(container.read(favoritesProvider), isEmpty);
  });
}
