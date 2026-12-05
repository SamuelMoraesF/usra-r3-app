import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'session_report_request.dart';

JSObject encodeReport(SessionReportRequest request) =>
    {
          'metadata': jsonEncode(request.metadata),
          'logo': request.logoBytes.toJS,
          'maps': request.mapImages.map(
            (key, bytes) => MapEntry(key, bytes.toJS),
          ),
        }.jsify()!
        as JSObject;

SessionReportRequest decodeReport(JSObject data) {
  final maps = data.getProperty<JSObject>('maps'.toJS);
  final metadata =
      jsonDecode(data.getProperty<JSString>('metadata'.toJS).toDart)
          as Map<String, dynamic>;
  return SessionReportRequest.fromMetadata(
    metadata,
    data.getProperty<JSUint8Array>('logo'.toJS).toDart,
    {
      for (final key
          in (metadata['mapKeys'] as List?)?.cast<String>() ??
              const ['simplex', 'repeater'])
        if (maps.getProperty<JSUint8Array?>(key.toJS) case final bytes?)
          key: bytes.toDart,
    },
  );
}
