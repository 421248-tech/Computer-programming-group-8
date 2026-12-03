//Ian Gorchos

PGraphics canvas;

// Screen state & run tracking variables
char screen = 'p'; // 'p' = play (starts immediately), 'e' = end
int strokeCount = 0;
int playStartedAt = 0;
int finalTimeSeconds = 0;

// UI Button coordinates for Finish and Restart
int finishBtnX = 640, finishBtnY = 545, finishBtnW = 150, finishBtnH = 45;
int restartBtnX = 300, restartBtnY = 525, restartBtnW = 200, restartBtnH = 45;

void setup() {
  size(800, 600);
  canvas = createGraphics(800, 600);
  canvas.noSmooth();  
  clearCanvas();
  updateColors();
  updateBox(); 
  pencilImg = loadImage("Pencil.png");
  eraserImg = loadImage("Eraser.png");
  bucketImg = loadImage("Bucket.png");
  playStartedAt = millis();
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
  drawToolbar();
  drawColorButton();
  drawControls();
  drawInfoPanel();
  drawFinishButton();
  
  if (showSettings) {
    drawSettings();
  }
  if (showPalette) {
    drawPalette();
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
  rect(10, 545, 340, 45, 8);

  fill(textColor);
  textAlign(LEFT, CENTER);
  textSize(13);
  text("Tool: " + toolName + " (" + activeSize + "px)   |   Strokes: " + strokeCount + "   |   Time: " + elapsedSec + "s", 22, 567);
  textAlign(LEFT, TOP);
}

// FINISH DRAWING BUTTON
void drawFinishButton() {
  stroke(lineColor);
  strokeWeight(1);
  if (overRect(finishBtnX, finishBtnY, finishBtnW, finishBtnH)) {
    fill(activeColor);
  } else {
    fill(buttonColor);
  }
  rect(finishBtnX, finishBtnY, finishBtnW, finishBtnH, 8);

  fill(textColor);
  textAlign(CENTER, CENTER);
  textSize(14);
  text("Finish Drawing", finishBtnX + finishBtnW / 2, finishBtnY + finishBtnH / 2);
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
  text("Total Strokes Used: " + strokeCount + "   |   Time Spent: " + finalTimeSeconds + " seconds", width / 2, 68);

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
  stroke(lineColor);
  strokeWeight(2);
  if (overRect(restartBtnX, restartBtnY, restartBtnW, restartBtnH)) {
    fill(activeColor);
  } else {
    fill(buttonColor);
  }
  rect(restartBtnX, restartBtnY, restartBtnW, restartBtnH, 10);

  fill(textColor);
  textAlign(CENTER, CENTER);
  textSize(16);
  text("Draw Again (or press R)", restartBtnX + restartBtnW / 2, restartBtnY + restartBtnH / 2);
  textAlign(LEFT, TOP);
}

// Helper to reset and begin a new drawing session
void startNewSession() {
  clearCanvas();
  strokeCount = 0;
  playStartedAt = millis();
  showPalette = false;
  showSettings = false;
  screen = 'p';
}
