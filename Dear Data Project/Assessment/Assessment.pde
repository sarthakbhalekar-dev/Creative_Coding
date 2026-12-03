// My Balcony Diary - London Through My Window

ArrayList<Observation> observations = new ArrayList<Observation>();

PFont titleFont, dataFont, italicFont;
Table logTable;

int currentRow = 0;
// Toggle with 'P'
boolean autoPlay = false;
int lastPlaySwitch = 0;
float cloudX = 130;
float cloudSpeed = 0.5;

void setup() {
  size(1000, 700);
  smooth(8);
  titleFont  = createFont("Georgia-BoldItalic", 24);
  italicFont = createFont("Georgia-Italic", 14);
  dataFont   = createFont("Avenir", 12);

  logTable = loadTable("Observations.csv", "header");
  for (TableRow row : logTable.rows()) {
    observations.add(new Observation(row));
  }
}

void draw() {
  if (autoPlay && millis() - lastPlaySwitch > 1300) {
    currentRow = (currentRow + 1) % observations.size();
    lastPlaySwitch = millis();
  }

  Observation observation = observations.get(currentRow);

  String sky = observation.sky;
  String lights = observation.lights;
  int day = observation.day;
  int timeMin = observation.timeMin;
  String street = observation.street;

  // 1. Dynamic Sky Gradient
  drawSky(sky);

  // 2. Draw & Move the Cloud
  drawCloud(cloudX, 190, sky);
  cloudX += cloudSpeed;
  // Reset Cloud Position When It Moves Off-Screen
  if (cloudX > width + 100) {
    cloudX = -150;
  }

  // 3. Building & Windows
  noStroke();
  color windowColor = lights.equals("On") ? color(255, 220, 120) : color(95, 110, 125);

  // Main Building
  fill(65, 70, 80);
  rect(230, 150, 140, height - 150);
  fill(50, 55, 65);
  rect(225, 140, 150, 15);

  // Windows
  strokeWeight(2);
  for (int floor = 0; floor < 5; floor++) {
    for (int column = 0; column < 3; column++) {
      int windowX = 245 + column * 40;
      int windowY = 170 + floor * 55;

      // Window Frame
      fill(35, 40, 50);
      rect(windowX - 2, windowY - 2, 29, 34);

      // Window Glass
      fill(windowColor);
      rect(windowX, windowY, 25, 30);

      // Center Divider
      stroke(45, 50, 60);
      line(windowX + 12, windowY, windowX + 12, windowY + 30);
      noStroke();
    }
  }

  // 4. Data Display Text
  drawUI(observation);
}

//Custom Methods

void drawUI(Observation obs) {
  color txtCol = isNight(obs.sky) ? 235 : 30;

  textFont(titleFont);
  textSize(24);
  textAlign(LEFT);
  fill(txtCol);
  text("My Balcony Diary", 20, 35);

  textFont(dataFont);
  textSize(12);
  textAlign(CENTER);
  fill(txtCol);
  text("Day: " + obs.day
    + "  |  Time: " + formatTime(obs.timeMin)
    + "  |  Sky: " + obs.sky
    + "  |  Street: " + obs.street, width / 2, 68);

  text("Observation " + (currentRow + 1)
    + " / " + observations.size()
    + "   (← / → to step, P to " + (autoPlay ? "pause" : "auto-play") + ")", width / 2, 125);
}

void drawCloud(float x, float y, String sky) {
  noStroke();
  fill(isNight(sky) ? 180 : 245); // Darken Cloud at Night
  ellipse(x, y, 100, 45);
  ellipse(x + 45, y - 10, 90, 55);
  ellipse(x + 85, y + 5, 100, 40);
}

void keyPressed() {
  if (key == 'p' || key == 'P') {
    autoPlay = !autoPlay;
    lastPlaySwitch = millis();
  } else if (keyCode == RIGHT) {
    autoPlay = false;
    currentRow = (currentRow + 1) % observations.size();
  } else if (keyCode == LEFT) {
    autoPlay = false;
    currentRow = (currentRow - 1 + observations.size()) % observations.size();
  }
}

void mousePressed() {
}

void mouseDragged() {
}

void mouseReleased() {
}

void drawSky(String sky) {
  color topColor;
  color bottomColor;

  if (isNight(sky)) {
    topColor = color(65, 65, 105);
    bottomColor = color(145, 125, 165);
  } else if (sky.contains("Dusk") ||
    sky.contains("Sunset") ||
    sky.contains("Dawn")) {
    topColor = color(190, 155, 195);
    bottomColor = color(255, 195, 170);
  } else if (sky.equals("Sunny") ||
    sky.equals("Clear")) {
    topColor = color(155, 195, 225);
    bottomColor = color(250, 215, 205);
  } else if (sky.contains("Rain")) {
    topColor = color(130, 145, 175);
    bottomColor = color(195, 185, 200);
  } else {
    topColor = color(165, 175, 195);
    bottomColor = color(225, 210, 210);
  }

  // Draw Horizontal Lines to Create the Gradient
  for (int y = 0; y < height; y++) {
    float amount = map(y, 0, height - 1, 0, 1);
    color blended = lerpColor(topColor, bottomColor, amount);

    stroke(blended);
    line(0, y, width, y);
  }
  noStroke();
}

boolean isNight(String sky) {
  return sky.contains("Night");
}

String formatTime(int minutes) {
  int hours = minutes / 60;
  int mins = minutes % 60;

  return nf(hours, 2) + ":" + nf(mins, 2);
}

