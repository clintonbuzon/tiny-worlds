import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tiny_worlds/core/storage/progress_store.dart';
import 'package:tiny_worlds/games/choo_choo/models/train_design.dart';
import 'package:tiny_worlds/games/ocean_boats/models/boat_design.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/planet_world.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/rocket_design.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('inMemory starts with defaults and tracks updates safely', () {
    final store = TinyWorldsProgress.inMemory();
    expect(store.rocketDesign, const RocketDesign.defaultDesign());
    expect(store.trainDesign, const TrainDesign.defaultDesign());
    expect(store.boatDesign, const BoatDesign.defaultDesign());
    expect(store.visitedPlanets, <PlanetId>{PlanetId.earth});
    expect(store.totalStars, 0);
    expect(store.totalMissionsCompleted, 0);

    int notifications = 0;
    store.addListener(() => notifications++);

    store.addStars(5);
    store.addStars(0);
    store.addStars(-2);
    store.recordVisitedPlanet(PlanetId.mars);
    store.recordVisitedPlanet(PlanetId.mars); // duplicate should not re-notify
    store.recordRocketMissionComplete(bonusStars: 3);
    store.recordTrainRouteComplete(bonusStars: 4);
    store.recordBoatQuestComplete(bonusStars: 2);

    expect(store.totalStars, 14);
    expect(store.visitedPlanets, <PlanetId>{PlanetId.earth, PlanetId.mars});
    expect(store.rocketMissionsCompleted, 1);
    expect(store.trainRoutesCompleted, 1);
    expect(store.boatQuestsCompleted, 1);
    expect(store.totalMissionsCompleted, 3);
    expect(notifications, 5);
  });

  test('load and save round-trip custom builds, planets, stars, and missions',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final store = await TinyWorldsProgress.load();
    const rocket = RocketDesign(
      noseIndex: 4,
      bodyIndex: 2,
      finsIndex: 7,
      fireIndex: 9,
    );
    const train = TrainDesign(
      engineIndex: 3,
      carIndex: 5,
      wheelsIndex: 1,
      smokeIndex: 8,
    );
    const boat = BoatDesign(
      hullIndex: 2,
      sailIndex: 3,
      captainIndex: 1,
      wakeIndex: 7,
    );

    store.saveRocketDesign(rocket);
    store.saveTrainDesign(train);
    store.saveBoatDesign(boat);
    store.recordVisitedPlanet(PlanetId.jupiter);
    store.recordVisitedPlanet(PlanetId.neptune);
    store.addStars(11);
    store.recordRocketMissionComplete(bonusStars: 0);
    store.recordTrainRouteComplete(bonusStars: 3);
    store.recordBoatQuestComplete(bonusStars: 3);

    // Give fire-and-forget SharedPreferences writes a microtask turn.
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final reloaded = await TinyWorldsProgress.load();
    expect(reloaded.rocketDesign, rocket);
    expect(reloaded.trainDesign, train);
    expect(reloaded.boatDesign, boat);
    expect(
      reloaded.visitedPlanets,
      <PlanetId>{PlanetId.earth, PlanetId.jupiter, PlanetId.neptune},
    );
    expect(reloaded.totalStars, 17);
    expect(reloaded.rocketMissionsCompleted, 1);
    expect(reloaded.trainRoutesCompleted, 1);
    expect(reloaded.boatQuestsCompleted, 1);
    expect(reloaded.totalMissionsCompleted, 3);
  });
}
