import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../games/choo_choo/models/train_design.dart';
import '../../games/ocean_boats/models/boat_design.dart';
import '../../games/rocket_adventure/models/planet_world.dart';
import '../../games/rocket_adventure/models/rocket_design.dart';
import '../../games/sky_pilots/models/plane_design.dart';

/// Persistent cross-game progress and custom vehicle designs for Tiny Worlds.
///
/// Backed by [SharedPreferences] on device, with an [inMemory] constructor for
/// zero-I/O unit and widget tests.
class TinyWorldsProgress extends ChangeNotifier {
  TinyWorldsProgress({
    this._prefs,
    RocketDesign? rocketDesign,
    TrainDesign? trainDesign,
    BoatDesign? boatDesign,
    PlaneDesign? planeDesign,
    Set<PlanetId>? visitedPlanets,
    int totalStars = 0,
    int rocketMissionsCompleted = 0,
    int trainRoutesCompleted = 0,
    int boatQuestsCompleted = 0,
    int planeFlightsCompleted = 0,
  })  : _rocketDesign = rocketDesign ?? const RocketDesign.defaultDesign(),
        _trainDesign = trainDesign ?? const TrainDesign.defaultDesign(),
        _boatDesign = boatDesign ?? const BoatDesign.defaultDesign(),
        _planeDesign = planeDesign ?? const PlaneDesign.defaultDesign(),
        _visitedPlanets = <PlanetId>{
          PlanetId.earth,
          ...?visitedPlanets,
        },
        _totalStars = totalStars < 0 ? 0 : totalStars,
        _rocketMissionsCompleted =
            rocketMissionsCompleted < 0 ? 0 : rocketMissionsCompleted,
        _trainRoutesCompleted =
            trainRoutesCompleted < 0 ? 0 : trainRoutesCompleted,
        _boatQuestsCompleted =
            boatQuestsCompleted < 0 ? 0 : boatQuestsCompleted,
        _planeFlightsCompleted =
            planeFlightsCompleted < 0 ? 0 : planeFlightsCompleted;

  /// Creates an ephemeral in-memory store for tests or fallback startup.
  factory TinyWorldsProgress.inMemory() => TinyWorldsProgress();

  static const String _keyRocketNose = 'rocket_nose';
  static const String _keyRocketBody = 'rocket_body';
  static const String _keyRocketFins = 'rocket_fins';
  static const String _keyRocketFire = 'rocket_fire';

  static const String _keyTrainEngine = 'train_engine';
  static const String _keyTrainCar = 'train_car';
  static const String _keyTrainWheels = 'train_wheels';
  static const String _keyTrainSmoke = 'train_smoke';

  static const String _keyBoatHull = 'boat_hull';
  static const String _keyBoatSail = 'boat_sail';
  static const String _keyBoatCaptain = 'boat_captain';
  static const String _keyBoatWake = 'boat_wake';

  static const String _keyPlaneBody = 'plane_body';
  static const String _keyPlaneWings = 'plane_wings';
  static const String _keyPlanePilot = 'plane_pilot';
  static const String _keyPlaneTrail = 'plane_trail';

  static const String _keyVisitedPlanets = 'visited_planets';
  static const String _keyTotalStars = 'total_stars';
  static const String _keyRocketMissions = 'rocket_missions_completed';
  static const String _keyTrainRoutes = 'train_routes_completed';
  static const String _keyBoatQuests = 'boat_quests_completed';
  static const String _keyPlaneFlights = 'plane_flights_completed';

  final SharedPreferences? _prefs;
  RocketDesign _rocketDesign;
  TrainDesign _trainDesign;
  BoatDesign _boatDesign;
  PlaneDesign _planeDesign;
  final Set<PlanetId> _visitedPlanets;
  int _totalStars;
  int _rocketMissionsCompleted;
  int _trainRoutesCompleted;
  int _boatQuestsCompleted;
  int _planeFlightsCompleted;

  RocketDesign get rocketDesign => _rocketDesign;
  TrainDesign get trainDesign => _trainDesign;
  BoatDesign get boatDesign => _boatDesign;
  PlaneDesign get planeDesign => _planeDesign;

  /// Unmodifiable snapshot of visited Solar System destinations.
  Set<PlanetId> get visitedPlanets => Set<PlanetId>.unmodifiable(_visitedPlanets);

  int get totalStars => _totalStars;
  int get rocketMissionsCompleted => _rocketMissionsCompleted;
  int get trainRoutesCompleted => _trainRoutesCompleted;
  int get boatQuestsCompleted => _boatQuestsCompleted;
  int get planeFlightsCompleted => _planeFlightsCompleted;

  int get totalMissionsCompleted =>
      _rocketMissionsCompleted +
      _trainRoutesCompleted +
      _boatQuestsCompleted +
      _planeFlightsCompleted;

  /// Loads saved Tiny Worlds progress from [SharedPreferences].
  ///
  /// Falls back cleanly to [TinyWorldsProgress.inMemory] if platform storage is
  /// unavailable so gameplay is never interrupted.
  static Future<TinyWorldsProgress> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rocketDesign = RocketDesign(
        noseIndex: prefs.getInt(_keyRocketNose) ?? 0,
        bodyIndex: prefs.getInt(_keyRocketBody) ?? 0,
        finsIndex: prefs.getInt(_keyRocketFins) ?? 0,
        fireIndex: prefs.getInt(_keyRocketFire) ?? 0,
      );
      final trainDesign = TrainDesign(
        engineIndex: prefs.getInt(_keyTrainEngine) ?? 0,
        carIndex: prefs.getInt(_keyTrainCar) ?? 0,
        wheelsIndex: prefs.getInt(_keyTrainWheels) ?? 0,
        smokeIndex: prefs.getInt(_keyTrainSmoke) ?? 0,
      );
      final boatDesign = BoatDesign(
        hullIndex: prefs.getInt(_keyBoatHull) ?? 0,
        sailIndex: prefs.getInt(_keyBoatSail) ?? 0,
        captainIndex: prefs.getInt(_keyBoatCaptain) ?? 0,
        wakeIndex: prefs.getInt(_keyBoatWake) ?? 0,
      );
      final planeDesign = PlaneDesign(
        bodyIndex: prefs.getInt(_keyPlaneBody) ?? 0,
        wingsIndex: prefs.getInt(_keyPlaneWings) ?? 0,
        pilotIndex: prefs.getInt(_keyPlanePilot) ?? 0,
        trailIndex: prefs.getInt(_keyPlaneTrail) ?? 0,
      );
      final savedNames =
          prefs.getStringList(_keyVisitedPlanets) ?? const <String>[];
      final visited = <PlanetId>{PlanetId.earth};
      for (final name in savedNames) {
        for (final id in PlanetId.values) {
          if (id.name == name) {
            visited.add(id);
            break;
          }
        }
      }
      return TinyWorldsProgress(
        prefs: prefs,
        rocketDesign: rocketDesign,
        trainDesign: trainDesign,
        boatDesign: boatDesign,
        planeDesign: planeDesign,
        visitedPlanets: visited,
        totalStars: prefs.getInt(_keyTotalStars) ?? 0,
        rocketMissionsCompleted: prefs.getInt(_keyRocketMissions) ?? 0,
        trainRoutesCompleted: prefs.getInt(_keyTrainRoutes) ?? 0,
        boatQuestsCompleted: prefs.getInt(_keyBoatQuests) ?? 0,
        planeFlightsCompleted: prefs.getInt(_keyPlaneFlights) ?? 0,
      );
    } catch (_) {
      return TinyWorldsProgress.inMemory();
    }
  }

  void saveRocketDesign(RocketDesign design) {
    if (_rocketDesign == design) return;
    _rocketDesign = design;
    notifyListeners();
    _persistRocketDesign();
  }

  void saveTrainDesign(TrainDesign design) {
    if (_trainDesign == design) return;
    _trainDesign = design;
    notifyListeners();
    _persistTrainDesign();
  }

  void saveBoatDesign(BoatDesign design) {
    if (_boatDesign == design) return;
    _boatDesign = design;
    notifyListeners();
    _persistBoatDesign();
  }

  void savePlaneDesign(PlaneDesign design) {
    if (_planeDesign == design) return;
    _planeDesign = design;
    notifyListeners();
    _persistPlaneDesign();
  }

  void recordVisitedPlanet(PlanetId planet) {
    final added = _visitedPlanets.add(planet);
    if (!added) return;
    notifyListeners();
    _persistVisitedPlanets();
  }

  void addStars(int count) {
    if (count <= 0) return;
    _totalStars += count;
    notifyListeners();
    _persistTotalStars();
  }

  void recordRocketMissionComplete({int bonusStars = 3}) {
    _rocketMissionsCompleted++;
    if (bonusStars > 0) {
      _totalStars += bonusStars;
    }
    notifyListeners();
    _persistCounters();
  }

  void recordTrainRouteComplete({int bonusStars = 3}) {
    _trainRoutesCompleted++;
    if (bonusStars > 0) {
      _totalStars += bonusStars;
    }
    notifyListeners();
    _persistCounters();
  }

  void recordBoatQuestComplete({int bonusStars = 3}) {
    _boatQuestsCompleted++;
    if (bonusStars > 0) {
      _totalStars += bonusStars;
    }
    notifyListeners();
    _persistCounters();
  }

  void recordPlaneFlightComplete({int bonusStars = 3}) {
    _planeFlightsCompleted++;
    if (bonusStars > 0) {
      _totalStars += bonusStars;
    }
    notifyListeners();
    _persistCounters();
  }

  void _persistRocketDesign() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setInt(_keyRocketNose, _rocketDesign.noseIndex);
    prefs.setInt(_keyRocketBody, _rocketDesign.bodyIndex);
    prefs.setInt(_keyRocketFins, _rocketDesign.finsIndex);
    prefs.setInt(_keyRocketFire, _rocketDesign.fireIndex);
  }

  void _persistTrainDesign() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setInt(_keyTrainEngine, _trainDesign.engineIndex);
    prefs.setInt(_keyTrainCar, _trainDesign.carIndex);
    prefs.setInt(_keyTrainWheels, _trainDesign.wheelsIndex);
    prefs.setInt(_keyTrainSmoke, _trainDesign.smokeIndex);
  }

  void _persistBoatDesign() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setInt(_keyBoatHull, _boatDesign.hullIndex);
    prefs.setInt(_keyBoatSail, _boatDesign.sailIndex);
    prefs.setInt(_keyBoatCaptain, _boatDesign.captainIndex);
    prefs.setInt(_keyBoatWake, _boatDesign.wakeIndex);
  }

  void _persistPlaneDesign() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setInt(_keyPlaneBody, _planeDesign.bodyIndex);
    prefs.setInt(_keyPlaneWings, _planeDesign.wingsIndex);
    prefs.setInt(_keyPlanePilot, _planeDesign.pilotIndex);
    prefs.setInt(_keyPlaneTrail, _planeDesign.trailIndex);
  }

  void _persistVisitedPlanets() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setStringList(
      _keyVisitedPlanets,
      _visitedPlanets.map((p) => p.name).toList(growable: false),
    );
  }

  void _persistTotalStars() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setInt(_keyTotalStars, _totalStars);
  }

  void _persistCounters() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setInt(_keyTotalStars, _totalStars);
    prefs.setInt(_keyRocketMissions, _rocketMissionsCompleted);
    prefs.setInt(_keyTrainRoutes, _trainRoutesCompleted);
    prefs.setInt(_keyBoatQuests, _boatQuestsCompleted);
    prefs.setInt(_keyPlaneFlights, _planeFlightsCompleted);
  }
}
