import 'models/race_model.dart';

abstract interface class IScheduleRepository {
  Future<List<RaceModel>> getSeasonSchedule();
  Future<List<PodiumDriver>> getPodiumForRound(String round);
}