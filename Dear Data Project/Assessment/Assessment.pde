// My Balcony Diary - London Through My Window

ArrayList<Observation> observations = new ArrayList<Observation>();

PFont titleFont, dataFont;

Table logTable;
int currentRow = 0;

boolean autoPlay = false;
boolean showClock = false;
int lastPlaySwitch = 0;

float cloud1X = 150;
float cloud2X = 620;

float cabX = 520;
float busX = 120;
float carX = 820;

void setup() {
  size(1000, 700);
  titleFont = createFont("Georgia-Bold", 22);
  dataFont = createFont("Avenir", 14);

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
    randomSeed(frameCount);
    stroke(215, 225, 245, 130);
    strokeWeight(1.5);
    for (int i = 0; i < 80; i++) {
      float rx = random(width);
      float ry = random(height - 30);
      line(rx, ry, rx - 4, ry + 14);
    }
    noStroke();
  }

  boolean lightsOn = obs.lights.equals("On");
  float groundY = height - 112;
  drawBuildings(groundY, lightsOn);
  drawStreet(groundY, obs.street, lightsOn);
  if (showClock) {
    drawClockOverlay();
  }
  drawUI(obs, isNight);
}

//Custom Methods

void drawUI(Observation obs, boolean isNight) {
  noStroke();
  if (isNight || showClock) {
    fill(245);
  } else {
    fill(30);
  }

  // Title with Georgia-Bold
  textFont(titleFont);
  textSize(22);
  textAlign(LEFT, TOP);
  text("My Balcony Diary - Day " + obs.day + ", " + formatTime(obs.timeMin), 28, 20);

  // Subtitle & Controls with Avenir
  textFont(dataFont);
  textSize(13);
  text("Observation #" + (currentRow + 1) + " of " + observations.size()
    + " | " + obs.sky + " Sky | " + obs.street + " Traffic | Lights " + obs.lights.toLowerCase(), 28, 50);

  textAlign(RIGHT, TOP);
  String playLabel = "Auto-Play";
  if (autoPlay) {
    playLabel = "Pause";
  }
  String clockLabel = "Clock Chart";
  if (showClock) {
    clockLabel = "Close Chart";
  }
  text("<- / -> : Step | P : " + playLabel + " | SPACE : " + clockLabel, width - 28, 26);
}

void drawCloud(float x, float y, float size) {
  ellipse(x, y, 120 * size, 50 * size);
  ellipse(x + 54 * size, y - 11 * size, 105 * size, 60 * size);
  ellipse(x + 102 * size, y + 5 * size, 114 * size, 45 * size);
}

void drawBuildings(float groundY, boolean lightsOn) {
  stroke(25, 28, 35);
  strokeWeight(1.5);

  // Window Color (Based on Lights)
  color winColor = color(165, 195, 215);
  if (lightsOn) {
    winColor = color(255, 220, 120);
  }

  // Left Houses
  fill(158, 72, 60);
  rect(50, groundY - 235, 145, 235);

  fill(196, 174, 128);
  rect(195, groundY - 220, 145, 220);

  // Right Houses
  fill(146, 68, 58);
  rect(660, groundY - 230, 145, 230);

  fill(184, 164, 124);
  rect(805, groundY - 210, 145, 210);

  // Windows for Side Houses
  fill(winColor);
  for (int row = 0; row < 3; row++) {
    for (int col = 0; col < 2; col++) {
      rect(76 + col * 62, groundY - 210 + row * 62, 30, 38);
      rect(221 + col * 62, groundY - 195 + row * 62, 30, 38);
      rect(686 + col * 62, groundY - 205 + row * 62, 30, 38);
      if (row < 2) {
        rect(833 + col * 62, groundY - 188 + row * 54, 28, 32);
      }
    }
  }
  // Corner Cafe
  fill(28, 68, 52);
  rect(811, groundY - 66, 133, 66);
  fill(winColor);
  rect(821, groundY - 48, 83, 36);
  fill(185, 45, 45);
  rect(803, groundY - 54, 149, 12);

  // Center Apartment Block
  float bW = 230;
  float bH = 315;
  float bX = (width - bW) / 2;
  float bY = groundY - bH;

  fill(218, 206, 184);
  rect(bX, bY, bW, bH);
  fill(175, 162, 140);
  rect(bX - 8, bY - 14, bW + 16, 16);

  // Center Apartment Windows
  fill(winColor);
  for (int row = 0; row < 5; row++) {
    for (int col = 0; col < 4; col++) {
      rect(bX + 24 + col * 49, bY + 22 + row * 56, 30, 34);
    }
  }
}

void drawStreet(float roadY, String street, boolean lightsOn) {
  stroke(25, 28, 35);
  strokeWeight(1.5);

  // Road & Pavement
  fill(135, 135, 140);
  rect(0, roadY, width, 15);
  fill(44, 48, 55);
  rect(0, roadY + 15, width, height - roadY - 15);

  // Road Markings & Zebra Crossing
  fill(225);
  int zebraX = 480;
  for (int y = int(roadY + 22); y <= int(roadY + 70); y += 12) {
    rect(zebraX, y, 42, 6);
  }
  for (int x = 20; x < width; x += 75) {
    if (x < zebraX - 45 || x > zebraX + 45) {
      rect(x, roadY + 46, 38, 4);
    }
  }
  // Street Lamps
  int[] lampX = {355, 645};
  for (int i = 0; i < lampX.length; i++) {
    int lx = lampX[i];
    if (lightsOn) {
      noStroke();
      fill(255, 225, 140, 45);
      triangle(lx, roadY - 72, lx - 35, roadY, lx + 35, roadY);
      stroke(25, 28, 35);
      strokeWeight(1.5);
    }
    fill(30);
    rect(lx - 2, roadY - 68, 4, 68);
    if (lightsOn) {
      fill(255, 235, 150);
    } else {
      fill(170, 185, 195);
    }
    rect(lx - 7, roadY - 78, 14, 10);
  }

  // Traffic Level
  String s = street.toLowerCase();
  int traffic = 1;
  float speed = 0.6;

  if (s.contains("medium")) {
    traffic = 2;
    speed = 1.1;
  }

  // Blue Car
  if (traffic >= 2) {
    fill(70, 95, 125);
    rect(carX, roadY + 14, 64, 13, 4);
    rect(carX + 12, roadY + 3, 38, 13, 4);
    fill(18);
    ellipse(carX + 14, roadY + 29, 13, 13);
    ellipse(carX + 50, roadY + 29, 13, 13);

    carX -= 1.4 * speed;
    if (carX < -90) {
      carX = width + 80;
    }
  }

  // Black Cab
  fill(26);
  rect(cabX, roadY + 42, 68, 14, 4);
  rect(cabX + 10, roadY + 30, 42, 14, 4);
  fill(255, 175, 40);
  rect(cabX + 27, roadY + 26, 10, 4);
  fill(18);
  ellipse(cabX + 15, roadY + 58, 14, 14);
  ellipse(cabX + 53, roadY + 58, 14, 14);

  cabX += 1.3 * speed;
  if (cabX > width + 90) {
    cabX = -90;
  }

  // Red Bus
  if (traffic >= 2) {
    fill(200, 25, 30);
    rect(busX, roadY + 14, 115, 48, 5);
    fill(240);
    rect(busX, roadY + 38, 115, 3);
    fill(25);
    ellipse(busX + 25, roadY + 63, 17, 17);
    ellipse(busX + 90, roadY + 63, 17, 17);

    busX += 1.0 * speed;
    if (busX > width + 140) {
      busX = -150;
    }
  }

  // Balcony Railing
  float railTop = height - 32;
  fill(26, 28, 34);
  for (int x = 20; x < width; x += 48) {
    rect(x, railTop, 5, 32);
  }
  fill(38, 40, 46);
  rect(0, railTop - 6, width, 9);
}


void keyPressed() {
  if (key == ' ') {
    showClock = !showClock;
  } else if (key == 'p' || key == 'P') {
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

void drawClockOverlay() {
  noStroke();
  fill(12, 16, 40, 210);
  rect(0, 75, width, height - 75);

  float cx = width / 2;
  float cy = height / 2 + 25;

  // 12 Concentric Day Rings
  noFill();
  stroke(255, 45);
  strokeWeight(1);
  for (int d = 1; d <= 12; d++) {
    ellipse(cx, cy, (60 + d * 18) * 2, (60 + d * 18) * 2);
  }

  // Clock Time Labels
  noStroke();
  fill(255, 195);
  textFont(dataFont);
  textAlign(CENTER, CENTER);
  textSize(12);
  text("00:00", cx, cy - 292);
  text("12:00", cx, cy + 292);
  text("06:00", cx + 305, cy);
  text("18:00", cx - 305, cy);
  // Plot Observations
  for (int i = 0; i < observations.size(); i++) {
    Observation o = observations.get(i);
    PVector pos = clockPos(o, cx, cy);
    float sz = o.street.toLowerCase().contains("medium") ? 9 : 6;
    if (o.lights.equals("On")) {
      fill(255, 220, 100, 75);
      ellipse(pos.x, pos.y, sz + 8, sz + 8);
    }
    fill(getSkyColor(o.sky), 240);
    ellipse(pos.x, pos.y, sz, sz);
    if (dist(mouseX, mouseY, pos.x, pos.y) < 8) {
      currentRow = i;
    }
    if (i == currentRow) {
      noFill();
      stroke(255);
      strokeWeight(2);
      ellipse(pos.x, pos.y, sz + 9, sz + 9);
      noStroke();
    }
  }
  textAlign(LEFT, BOTTOM);
  fill(240, 210);
  textSize(12);
  text("Ring = Day (1-12)  |  Angle = Time  |  Size = Traffic  |  Glow = Lights On", 28, height - 22);
}

PVector clockPos(Observation o, float cx, float cy) {
  float a = map(o.timeMin, 0, 1440, -HALF_PI, TWO_PI - HALF_PI);
  float r = 60 + o.day * 18;
  return new PVector(cx + cos(a) * r, cy + sin(a) * r);
}

color getSkyColor(String sky) {
  String s = sky.toLowerCase();
  if (s.contains("night")) return color(55, 70, 145);
  if (s.contains("sunny")) return color(255, 205, 55);
  if (s.contains("rain")) return color(70, 150, 225);
  if (s.contains("overcast")) return color(135, 145, 165);
  if (s.contains("cloudy")) return color(175, 190, 210);
  if (s.contains("dusk") || s.contains("sunset") || s.contains("dawn")) return color(255, 140, 95);
  return color(115, 195, 245);
}

String formatTime(int minutes) {
  int hours = minutes / 60;
  int mins = minutes % 60;

  return nf(hours, 2) + ":" + nf(mins, 2);
}
