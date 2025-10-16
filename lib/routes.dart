import 'package:get/get.dart';
import 'package:savemom/features/signin/signup/Initial/MomOrDad.dart';
import 'package:savemom/features/user/appointment/appointment_list.dart';
import 'package:savemom/features/user/appointment/create_appointment.dart';


class AppRoutes {
  static const String appointmentList = '/appointmentList';
  static const String appointmentCreate = '/appointmentCreate';
  static const String register = '/register';

  static final routes = [
    GetPage(name: appointmentList, page: () => AppointmentList()),
    GetPage(name: appointmentCreate, page: () => CreateAppointment()),
    GetPage(name: register, page: () => MomOrDad()),


    
  ];
}
