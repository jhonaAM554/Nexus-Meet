import 'package:battery_plus/battery_plus.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:light_sensor/light_sensor.dart';
import 'package:sensors_plus/sensors_plus.dart';


class SensorService {


  // ACELERÓMETRO
  
  Stream<AccelerometerEvent> acelerometro() {

    return accelerometerEventStream();

  }



  // GIROSCOPIO
  
  Stream<GyroscopeEvent> giroscopio() {

    return gyroscopeEventStream();

  }



  // SENSOR DE LUZ
  
  Stream<int> sensorLuz() {

    return LightSensor.luxStream();

  }



  // BRÚJULA
  
  Stream<double?> brujula() {

    return FlutterCompass.events?.map(
      (event) => event.heading,
    ) ?? Stream.value(null);

  }



  // GPS / UBICACIÓN
  
  Future<Position?> obtenerUbicacion() async {


    final servicioActivo =
        await Geolocator.isLocationServiceEnabled();


    if (!servicioActivo) {

      return null;

    }



    LocationPermission permiso =
        await Geolocator.checkPermission();



    if (permiso == LocationPermission.denied) {

      permiso =
          await Geolocator.requestPermission();

    }



    if (permiso == LocationPermission.denied ||
        permiso == LocationPermission.deniedForever) {

      return null;

    }



    return await Geolocator.getCurrentPosition();

  }




  // BATERÍA
  

  Future<int> nivelBateria() async {

    final battery = Battery();

    return await battery.batteryLevel;

  }




  Future<BatteryState> estadoBateria() async {

    final battery = Battery();

    return await battery.batteryState;

  }


}