// My Balcony Diary - London Through My Window

ArrayList<Observation> observations = new ArrayList<Observation>();

PFont titleFont, dataFont;

Table logTable;
int currentRow = 0;

boolean autoPlay = false;
int lastPlaySwitch = 0;

float cloud1X = 150;
float cloud2X = 620;

void setup() {
  size(1000, 700);
  smooth(8);
  titleFont  = createFont("Georgia-BoldItalic", 24);
  dataFont   = createFont("Avenir", 12);

  logTable = loadTable("Observations.csv", "header");
  for (TableRow row : logTable.rows()) {
    observations.add(new Observation(row));
  }
}

void draw() {
  if (autoPlay && millis() - lastPlaySwitch > 500) {
    currentRow = (currentRow + 1) % observations.size();
    lastPlaySwitch = millis();
  }

Observation obs = observations.get(currentRow);
  String sky = obs.sky.toLowerCase();
  boolean isNight = sky.contains("night");

  // Sky Background
  if (isNight) {
    background(28, 34, 72);
  } else if (sky.contains("dusk") || sky.contains("sunset") || sky.contains("dawn")) {
    background(168, 122, 180);
  } else if (sky.contains("rain")) {
    background(102, 118, 145);
  } else if (sky.contains("cloudy") || sky.contains("overcast")) {
    background(138, 152, 178);
  } else {
    background(115, 175, 225);
  }

  noStroke();

  // Sun, Moon & Stars
  float sunX = map(obs.timeMin, 0, 1440, 130, width - 130);
  float sunY = 170;
  if (obs.timeMin < 480 || obs.timeMin > 1080) {
    sunY = 230;
  }

  if (isNight) {
    randomSeed(42);
    fill(255, 250, 220, 200);
    for (int i = 0; i < 35; i++) {
      ellipse(random(40, width - 40), random(80, 300), 3, 3);
    }
    fill(245, 242, 220);
    ellipse(sunX, sunY, 34, 34);
  } else if (!sky.contains("rain") && !sky.contains("overcast")) {
    fill(255, 235, 160);
    ellipse(sunX, sunY, 44, 44);
  }

  // Moving Clouds
  if (isNight) {
    fill(170, 175, 200, 220);
  } else {
    fill(245, 245, 250, 225);
  }
  drawCloud(cloud1X, 185, 1.0);
  drawCloud(cloud2X, 235, 0.8);
  
  cloud1X += 0.45;
  cloud2X += 0.28;
  if (cloud1X > width + 140) {
    cloud1X = -160;
  }
  if (cloud2X > width + 140) {
    cloud2X = -160;
  }

  // Rain
  if (sky.contains("rain")) {
    stroke(215, 225, 245, 130);
    strokeWeight(1.5);
    for (int i = 0; i < 80; i++) {
      float rx = random(width);
      float ry = random(height - 30);
      line(rx, ry, rx - 4, ry + 14);
    }
    noStroke();
  }

  // 3. Building & Windows
  noStroke();
  color windowColor = obs.lights.equals("On") ? color(255, 220, 120) : color(95, 110, 125);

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
  drawUI(obs, isNight);
}

//Custom Methods

void drawUI(Observation obs, boolean isNight) {
  color txtCol = isNight ? 235 : 30;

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

void drawCloud(float x, float y, float size) {
  ellipse(x, y, 120 * size, 50 * size);
  ellipse(x + 54 * size, y - 11 * size, 105 * size, 60 * size);
  ellipse(x + 102 * size, y + 5 * size, 114 * size, 45 * size);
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



String formatTime(int minutes) {
  int hours = minutes / 60;
  int mins = minutes % 60;

  return nf(hours, 2) + ":" + nf(mins, 2);
}
