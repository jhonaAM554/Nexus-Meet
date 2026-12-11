import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class ReverbService {
  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();

  Future<void> conectar({
    required String token,
    required int circuloId,
    required Function(dynamic data) onMensaje,
  }) async {
    await _pusher.init(
      apiKey: 'zgpl4fhgdta3ngt53086',

      cluster: 'mt1',

      onEvent: (event) {
        if (event.eventName == 'MensajeEnviado') {
          onMensaje(event.data);
        }
      },

      onAuthorizer: (channelName, socketId, options) async {
        return {'auth': 'Bearer $token'};
      },
    );

    await _pusher.connect();

    await _pusher.subscribe(channelName: 'private-circulo.$circuloId');
  }

  Future<void> desconectar() async {
    await _pusher.disconnect();
  }
}
