class Observation {
  int id;
  int day;
  int timeMin;
  String sky;
  String street;
  String lights;

  Observation(TableRow row) {
    id = row.getInt("ID");
    day = row.getInt("Day");
    timeMin = row.getInt("Time_Min");
    sky = row.getString("Sky");
    street = row.getString("Street");
    lights = row.getString("Lights");
  }
}