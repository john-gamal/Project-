import 'package:flutter_bloc/flutter_bloc.dart';

class VisitEndedStateData {
  final int rating;
  const VisitEndedStateData({this.rating = 4});
}

class VisitEndedCubit extends Cubit<VisitEndedStateData> {
  VisitEndedCubit() : super(const VisitEndedStateData());
  void setRating(int value) => emit(VisitEndedStateData(rating: value));
}
