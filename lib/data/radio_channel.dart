const defaultRepeaterCallsign = 'PY3SMA';
const defaultRepeaterRxMhz = 145.370;
const defaultRepeaterTxMhz = 144.770;
const defaultRepeaterGrid = 'GG30BG78WC';
const defaultSimplexMhz = 146.520;
const uhfRepeaterGrid = 'GG30CH35GK';
const uhfRepeaterCallsign = 'PY3SMU';
const uhfRepeaterRxMhz = 439.775;
const uhfRepeaterTxMhz = 434.775;

double channelFrequencyMhz(String mode, double? mhz) =>
    mhz ?? (mode == 'simplex' ? defaultSimplexMhz : defaultRepeaterRxMhz);

String? channelRepeaterCallsign(String mode, double? mhz, String? callsign) =>
    callsign ??
    (mode == 'repeater' &&
            channelFrequencyMhz(mode, mhz) == defaultRepeaterRxMhz
        ? defaultRepeaterCallsign
        : null);

double? channelRepeaterTxMhz(String mode, double? mhz, double? txMhz) =>
    txMhz ??
    (mode == 'repeater' &&
            channelFrequencyMhz(mode, mhz) == defaultRepeaterRxMhz
        ? defaultRepeaterTxMhz
        : null);

String reportChannelKey(
  String mode,
  double? mhz,
  String? callsign,
  double? txMhz,
) {
  final rx = channelFrequencyMhz(mode, mhz);
  final name = channelRepeaterCallsign(mode, rx, callsign);
  final tx = channelRepeaterTxMhz(mode, rx, txMhz);
  return '$mode|$rx|${name ?? ''}|${tx ?? ''}';
}

String formatMhz(double mhz) => mhz
    .toStringAsFixed(6)
    .replaceFirstMapped(RegExp(r'(\.\d{3}\d*?)0+$'), (match) => match[1]!);
