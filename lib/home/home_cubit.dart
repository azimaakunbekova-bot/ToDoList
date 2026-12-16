import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math';

class HomeCubit extends Cubit<bool>{
  HomeCubit(): super(false);

  void changeTheme(){
    emit(!state);
  }
}