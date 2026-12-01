// My Balcony Diary - London Through My Window

ArrayList<Observation> observations =
  new ArrayList<Observation>();
// Variables
PFont myFont;
PFont dataFont;

Table logTable;
int currentRow = 0;
boolean draggingSlider = false;
float sliderLeft = 40;
float sliderRight = 560;

float cloudX = 130;
float cloudSpeed = 0.5;

// Setup
void setup() {
  size(600, 450);

  myFont = createFont("Zapfino", 16);
  dataFont = createFont("Avenir", 14);

  logTable = loadTable("Observations.csv", "header");
  for (TableRow row : logTable.rows()) {
    observations.add(new Observation(row));
  }
}

// Draw
void draw() {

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

  
  // 3. London Skyline
  noStroke();

  // Background window colours respond to observations
  color backgroundWindow;

  if (lights.equals("On")) {
    backgroundWindow = color(255, 220, 160);
  } else {
    backgroundWindow = color(75, 85, 110);
  }

  // LEFT BACKGROUND BUILDING
  fill(135, 120, 145);
  rect(65, 230, 125, 220);

  // Left rooftop
  fill(100, 90, 125);
  triangle(55, 230, 200, 230, 127, 185);

  // Left windows
  fill(backgroundWindow);
  rect(85, 260, 15, 22);
  rect(125, 260, 15, 22);
  rect(165, 260, 15, 22);
  rect(85, 305, 15, 22);
  rect(125, 305, 15, 22);
  rect(165, 305, 15, 22);


  // RIGHT BACKGROUND BUILDING
  fill(120, 115, 150);
  rect(405, 195, 130, 255);

  // Right rooftop
  fill(90, 85, 120);
  triangle(395, 195, 545, 195, 470, 150);

  // Right windows
  fill(backgroundWindow);
  rect(425, 225, 15, 22);
  rect(465, 225, 15, 22);
  rect(505, 225, 15, 22);
  rect(425, 270, 15, 22);
  rect(465, 270, 15, 22);
  rect(505, 270, 15, 22);


  // MAIN BUILDING
  fill(65, 70, 80);
  rect(230, 150, 140, height - 150);

  // Main building roof
  fill(50, 55, 65);
  rect(225, 140, 150, 15);

  // Main building windows
  for (int floor = 0; floor < 5; floor++) {
    for (int column = 0; column < 3; column++) {

      int windowX = 245 + column * 40;
      int windowY = 170 + floor * 55;

      fill(35, 40, 50);
      rect(windowX - 2, windowY - 2, 29, 34);

      if (lights.equals("On")) {
        fill(255, 220, 120);
      } else {
        fill(95, 110, 125);
      }

      rect(windowX, windowY, 25, 30);

      stroke(45, 50, 60);
      strokeWeight(2);
      line(windowX + 12, windowY,
        windowX + 12, windowY + 30);

      noStroke();
    }
  }

  // 5. Data Display Text

  // Title
  textFont(myFont);
  textSize(18);
  textAlign(LEFT);
  fill(isNight(sky) ? 235 : 30);
  text("My Balcony Diary", 20, 35);

  // Observation Details
  textFont(dataFont);
  textSize(12);
  textAlign(CENTER);
  fill(isNight(sky) ? 235 : 30);

  text("Day: " + day
    + "  |  Time: " + formatTime(timeMin)
    + "  |  Sky: " + sky
    + "  |  Street: " + street, width / 2, 68);

  // 6. Slider to Navigate Through The Observations
  float sliderY = 95;

  // Draw the Slider Track
  stroke(100);
  strokeWeight(2);
  line(sliderLeft, sliderY, sliderRight, sliderY);

  // Draw all 100 observation dots
  for (int i = 0; i < observations.size(); i++) {

    float dotX = map(i, 0, observations.size() - 1,
      sliderLeft, sliderRight);

    String dotSky = observations.get(i).sky;

    if (dotSky.contains("Night")) {
      fill(45, 55, 120);
    } else if (dotSky.contains("Rain") ||
      dotSky.contains("Cloudy") ||
      dotSky.contains("Overcast")) {
      fill(155, 175, 190);
    } else if (dotSky.contains("Dawn") ||
      dotSky.contains("Dusk") ||
      dotSky.contains("Sunset")) {
      fill(255, 155, 90);
    } else {
      fill(255, 220, 100);
    }

    noStroke();
    ellipse(dotX, sliderY, 5, 5);
  }
  // Map Current Observation to the Slider's Position
  float sliderX = map(currentRow, 0, logTable.getRowCount() - 1,
    sliderLeft, sliderRight);
  // Draw the Slider's Handle
  noStroke();
  fill(255, 180, 70);
  ellipse(sliderX, sliderY, 18, 18);
  // Display Current Observation Number
  textFont(dataFont);
  textAlign(CENTER);
  textSize(12);
  fill(isNight(sky) ? 235 : 30);

  text("Observation " + (currentRow + 1)
    + " / " + logTable.getRowCount(), width / 2, 125);
}

//Custom Methods

// Convert the Mouse's Horizontal Position into a CSV row
void updateSlider() {
  float sliderPosition = constrain(mouseX, sliderLeft, sliderRight);

  currentRow = round(map(sliderPosition, sliderLeft, sliderRight,
    0, logTable.getRowCount() - 1)); // Zero Based Indexing
}

// Draw the Combined Cloud relative to (x, y)
void drawCloud(float x, float y, String sky) {
  noStroke();
  fill(isNight(sky) ? 180 : 245); // Darken Cloud at Night
  ellipse(x, y, 100, 45);
  ellipse(x + 45, y - 10, 90, 55);
  ellipse(x + 85, y + 5, 100, 40);
}

// Slider Interaction (By The User)
void mousePressed() {
  if (mouseY >= 80 && mouseY <= 110) {
    draggingSlider = true;
    updateSlider();
  } else {
    currentRow = (currentRow + 1) % logTable.getRowCount(); // Due to Zero Based Indexing
  }
}

// Update Observation while Dragging
void mouseDragged() {
  if (draggingSlider) {
    updateSlider();
  }
}

// Stop Dragging when Mouse is Released
void mouseReleased() {
  draggingSlider = false;
}

// Convert Minutes to Readable Time
String formatTime(int minutes) {
  int hours = minutes / 60;
  int mins = minutes % 60;

  return nf(hours, 2) + ":" + nf(mins, 2);
}


// Draw Sky Gradient Based on the Sky Condition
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


// Check if the Sky Condition Indicates Night
boolean isNight(String sky) {
  return sky.contains("Night");
}

