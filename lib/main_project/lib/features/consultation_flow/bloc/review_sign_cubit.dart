import 'package:flutter_bloc/flutter_bloc.dart';

class ReviewSignStateData {
  final bool confirmed;
  const ReviewSignStateData({this.confirmed = false});
}

class ReviewSignCubit extends Cubit<ReviewSignStateData> {
  ReviewSignCubit() : super(const ReviewSignStateData());
  void setConfirmed(bool value) => emit(ReviewSignStateData(confirmed: value));
}
