// Ian Gorchos

PGraphics canvas;

// Screen state & run tracking variables
char screen = 'p'; // 'p' = play (starts immediately), 'e' = end
int strokeCount = 0;
int playStartedAt = 0;
int finalTimeSeconds = 0;
String statusBanner = "Keep drawing!";

// Collections & multiple instantiations of Button
ArrayList<Button> allButtons = new ArrayList<Button>();

Button finishBtn;
Button restartBtn;
Button themeBtn;
Button paletteBtn;
Button saveBtn;
Button settingsBtn;

// Timer for periodic milestone updates
Timer milestoneTimer;

void setup() {
  size(800, 600);
  canvas = createGraphics(800, 600);
  canvas.noSmooth();
  clearCanvas();
  updateColors();

  pencilImg = loadImage("Pencil.png");
  eraserImg = loadImage("Eraser.png");
  bucketImg = loadImage("Bucket.png");

  initButtons();
  updateBox();

  milestoneTimer = new Timer(5000); // Check drawing progress every 5 seconds
  startNewSession();
}

void initButtons() {
  allButtons.clear();

  finishBtn = new Button(640, 545, 150, 45, "Finish Drawing", 8, 14);
  restartBtn = new Button(300, 525, 200, 45, "Draw Again (or press R)", 10, 16);
  themeBtn = new Button(themeX, themeY, themeW, themeH, "Switch to Dark Mode", 5, 12);
  paletteBtn = new Button(paletteBtnX, paletteBtnY, paletteBtnW, paletteBtnH, "", 6, 12);
  saveBtn = new Button(saveBtnX, saveBtnY, toolBtnSize, toolBtnSize, "", 6, 12);
  settingsBtn = new Button(settingsBtnX, settingsBtnY, settingsBtnSize, settingsBtnSize, "", 5, 12);

  allButtons.add(finishBtn);
  allButtons.add(restartBtn);
  allButtons.add(themeBtn);
  allButtons.add(paletteBtn);
  allButtons.add(saveBtn);
  allButtons.add(settingsBtn);

  initToolButtons();
}

void draw() {
  switch (screen) {
    case 'p':
      drawPlay();
      break;
    case 'e':
      drawEnd();
      break;
  }
}

// PLAYABLE SCREEN
void drawPlay() {
  canvas.beginDraw();
  if (mousePressed && uiClick == false) {
    drawStroke();
  }
  canvas.endDraw();

  image(canvas, 0, 0);

  checkTimerEvents();

  drawToolbar();
  drawColorButton();
  drawControls();
  drawInfoPanel();
  finishBtn.display(false);

  if (showSettings) {
    drawSettings();
  }
  if (showPalette) {
    drawPalette();
  }
}

// Elapsed-time event check using Timer
void checkTimerEvents() {
  if (milestoneTimer.isFinished()) {
    int elapsedSec = (millis() - playStartedAt) / 1000;
    statusBanner = "Active: " + elapsedSec + "s elapsed";
    milestoneTimer.start();
  }
}

// SCORE / INFO PANEL
void drawInfoPanel() {
  int elapsedSec = (millis() - playStartedAt) / 1000;
  String toolName = "Pencil";
  int activeSize = penSize;

  if (currentTool == ERASER) {
    toolName = "Eraser";
    activeSize = eraserSize;
  } else if (currentTool == FILL) {
    toolName = "Bucket Fill";
  }

  stroke(lineColor);
  strokeWeight(1);
  fill(panelColor);
  rect(10, 545, 360, 45, 8);

  fill(textColor);
  textAlign(LEFT, CENTER);
  textSize(13);
  text("Tool: " + toolName + " (" + activeSize + "px)   |   Strokes: " + strokeCount +
       "   |   Time: " + elapsedSec + "s", 22, 567);
  textAlign(LEFT, TOP);
}

// CONCLUSION / END SCREEN
void drawEnd() {
  background(panelColor);

  fill(textColor);
  textAlign(CENTER, TOP);
  textSize(34);
  text("Nice Drawing!", width / 2, 22);

  // Display global run stats
  textSize(16);
  text("Total Strokes Used: " + strokeCount + "   |   Time Spent: " +
       finalTimeSeconds + " seconds", width / 2, 68);

  // Show the finished canvas image framed in the center
  int previewW = 520;
  int previewH = 390;
  int previewX = (width - previewW) / 2;
  int previewY = 105;

  stroke(lineColor);
  strokeWeight(3);
  noFill();
  rect(previewX - 2, previewY - 2, previewW + 4, previewH + 4);
  image(canvas, previewX, previewY, previewW, previewH);

  // Draw Again Button
  restartBtn.display(false);
}

// Helper to reset and begin a new drawing session
void startNewSession() {
  clearCanvas();
  strokeCount = 0;
  playStartedAt = millis();
  showPalette = false;
  showSettings = false;
  milestoneTimer.start();
  screen = 'p';
}
