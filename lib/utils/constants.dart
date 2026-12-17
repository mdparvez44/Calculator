import '../services/settings_service.dart';

const List<String> defaultMachines = [
  "A1",
  "A2",
  "B1",
  "B2",
  "C1",
  "C2",
  "D1",
  "D2",
  "E1",
  "E2",
  "F1",
  "F2",
  "G1",
  "G2",
  "H1",
  "H2",
  "I1",
  "I2",
  "J1",
  "J2",
  "K1",
  "K2",
  "L1",
  "L2",
  "M1",
  "M2",
];

const List<String> defaultPlants = ["TTK", "A", "B", "C", "D", "E", "F", "G"];

const List<String> defaultProductCodes = [
  "N53PM",
  "N53RM",
  "N40UM",
  "N56TCFM",
  "N56CFM",
  "R53DRM",
  "N58PM",
  "N58RM",
  "N53CM",
  "N53FCM",
  "NS3FCM",
  "N52FM",
  "N53FM",
  "N53THM",
  "N53TM",
  "N53DM",
  "N53CDM",
  "N53PCM",
  "Y53PM",
  "O53PM",
  "BULK",
  "190MM",
  "N49DSM",
  "N49ISM",
  "N49PM",
  "R53PM",
  "P53PM",
  "P53CM",
  "R53CM",
  "U49PM",
  "U53PM",
  "E49PM",
  "B53PM",
  "Y49PM",
];

List<String> get machines => SettingsService.instance.isInitialized
    ? SettingsService.instance.machines
    : defaultMachines;

List<String> get plants => SettingsService.instance.isInitialized
    ? SettingsService.instance.plants
    : defaultPlants;

List<String> get productCodes => SettingsService.instance.isInitialized
    ? SettingsService.instance.productCodes
    : defaultProductCodes;

const Set<String> boldProductCodes = {
  "N53PM",
  "N53RM",
  "N40UM",
  "N56TCFM",
  "N56CFM",
  "R53DRM",
  "N58PM",
  "N53CM",
  "N53THM",
  "N53DM",
  "N53CDM",
  "N53PCM",
  "N49PM",
  "R53PM",
  "Y49PM",
};

/// Truncates a double to 2 decimal places without rounding.
/// Example: 87.8199 -> 87.81, 87.8165 -> 87.81, 87.8099 -> 87.80.
double truncateTo2(double value) {
  if (value.isNaN || value.isInfinite) return 0.0;
  return (value * 100 + 1e-12).truncateToDouble() / 100;
}

/// Formats a double truncated to 2 decimal places as a String.
/// Ensures truncation occurs before string formatting.
String formatTruncated2(double value) {
  return truncateTo2(value).toStringAsFixed(2);
}
