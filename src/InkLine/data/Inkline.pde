// Ian Gorchos


// Main tab - Inkline Drawing App

PGraphics canvas;

// Screen state and drawing stats
char screen = 'p'; // 'p' = play, 'e' = end
String artistName = "Connor DeWeerd";
int strokeCount = 0;
int playStartedAt = 0;
int finalTimeSeconds = 0;
String statusBanner = "Keep drawing!";

// ArrayList to store all Button objects
ArrayList<Button> allButtons = new ArrayList<Button>();

Button finishBtn;
Button restartBtn;
Button themeBtn;
Button paletteBtn;
Button saveBtn;
Button settingsBtn;

// Timer object for tracking drawing milestones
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

  milestoneTimer = new Timer(5000);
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
  if (screen == 'p') {
    drawPlay();
  } else if (screen == 'e') {
    drawEnd();
  }
}

// Drawing screen
void drawPlay() {
  canvas.beginDraw();
  if (mousePressed == true && uiClick == false) {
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

  if (showSettings == true) {
    drawSettings();
  }
  if (showPalette == true) {
    drawPalette();
  }
}

// Check if 5 seconds have passed on the timer
void checkTimerEvents() {
  if (milestoneTimer.isFinished() == true) {
    int elapsedSec = (millis() - playStartedAt) / 1000;
    statusBanner = "Active: " + elapsedSec + "s elapsed";
    milestoneTimer.start();
  }
}

// Bottom info bar showing tool, strokes, and time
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
  text("Tool: " + toolName + " (" + activeSize + "px)   |   Strokes: " + strokeCount + "   |   Time: " + elapsedSec + "s", 22, 567);
  textAlign(LEFT, TOP);
}

// End screen after clicking Finish Drawing
void drawEnd() {
  background(panelColor);

  fill(textColor);
  textAlign(CENTER, TOP);

  // Author name at the very top
  textSize(18);
  text("Created by " + artistName, width / 2, 12);

  textSize(32);
  text("Nice Drawing!", width / 2, 36);

  // Display total strokes and time
  textSize(15);
  text("Total Strokes Used: " + strokeCount + "   |   Time Spent: " + finalTimeSeconds + " seconds", width / 2, 76);

  // Draw the finished picture in the middle
  int previewW = 500;
  int previewH = 375;
  int previewX = (width - previewW) / 2;
  int previewY = 112;

  stroke(lineColor);
  strokeWeight(3);
  noFill();
  rect(previewX - 2, previewY - 2, previewW + 4, previewH + 4);
  image(canvas, previewX, previewY, previewW, previewH);

  // Restart button
  restartBtn.display(false);
}

// Reset everything for a new drawing
void startNewSession() {
  clearCanvas();
  strokeCount = 0;
  playStartedAt = millis();
  showPalette = false;
  showSettings = false;
  milestoneTimer.start();
  screen = 'p';
}
