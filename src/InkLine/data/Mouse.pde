// Ian Hundley

int penSize = 3;
int eraserSize = 20;
boolean uiClick = false;

int boxX = 560;
int boxY = 10;
int boxW = 230;
int boxH = 181;
boolean controlsHidden = false;

void drawStroke() {
  if (mouseButton == LEFT && currentTool == PENCIL) {
    canvas.stroke(currentColor);
    canvas.strokeWeight(penSize);
    canvas.line(pmouseX, pmouseY, mouseX, mouseY);
  }
  // ian hundley, 'playable screen'
  if (mouseButton == RIGHT || (mouseButton == LEFT && currentTool == ERASER)) {
    canvas.stroke(255);
    canvas.strokeWeight(eraserSize);
    canvas.line(pmouseX, pmouseY, mouseX, mouseY);
  }
}

void adjustSize(int change) {
  if (currentTool == ERASER || (mousePressed && mouseButton == RIGHT)) {
    eraserSize = constrain(eraserSize + change * 2, 2, 100);
  } else {
    penSize = constrain(penSize + change, 1, 50);
  }
}

void mousePressed() {
  // Handle End Screen clicks
  if (screen == 'e') {
    if (restartBtn.isMouseOver()) {
      startNewSession();
    }
    return;
  }

  // --- PLAY SCREEN INTERACTIONS ---

  // Check "Finish Drawing" button
  if (finishBtn.isMouseOver()) {
    finalTimeSeconds = (millis() - playStartedAt) / 1000;
    screen = 'e';
    uiClick = true;
    return;
  }

  // Check Info Panel click so you don't draw behind it
  if (overRect(10, 545, 360, 45)) {
    uiClick = true;
    return;
  }

  if (paletteBtn.isMouseOver()) {
    showPalette = !showPalette;
    uiClick = true;
    return;
  }

  if (saveBtn.isMouseOver()) {
    uiClick = true;
    selectOutput("Save your drawing:", "saveCanvasToFile");
    return;
  }

  if (showPalette && overRect(palettePanelX, palettePanelY, palettePanelW, palettePanelH)) {
    uiClick = true;
    for (int i = 0; i < palette.length; i++) {
      if (overRect(swatchX(i), swatchY, swatchSize, swatchSize)) {
        currentColor = palette[i];
        showPalette = false;
        if (currentTool == ERASER) {
          currentTool = PENCIL;
        }
      }
    }
    return;
  }

  showPalette = false;

  for (int i = 0; i < toolBtns.size(); i++) {
    if (toolBtns.get(i).isMouseOver()) {
      currentTool = i;
      uiClick = true;
      return;
    }
  }

  if (overRect(toolbarX, toolbarY, toolbarW, toolbarH)) {
    uiClick = true;
    return;
  }

  if (settingsBtn.isMouseOver()) {
    showSettings = !showSettings;
    uiClick = true;
    return;
  }

  if (showSettings && overRect(panelX, panelY, panelW, panelH)) {
    uiClick = true;

    if (overRect(trackX1 - 10, trackY - 14, trackX2 - trackX1 + 20, 28)) {
      draggingSlider = true;
      updateSlider();
    }

    if (themeBtn.isMouseOver()) {
      darkMode = !darkMode;
      updateColors();
      themeBtn.label = darkMode ? "Switch to Light Mode" : "Switch to Dark Mode";
    }
    return;
  }

  if (overRect(boxX, boxY, boxW, boxH)) {
    uiClick = true;
    return;
  }

  // If clicking on the canvas, count it as a stroke/action
  strokeCount++;

  if (mouseButton == LEFT && currentTool == FILL) {
    floodFill(mouseX, mouseY);
  }
}

void mouseDragged() {
  if (draggingSlider) {
    updateSlider();
  }
}

void mouseReleased() {
  draggingSlider = false;
  uiClick = false;
}

void mouseWheel(MouseEvent event) {
  adjustSize(-event.getCount() * sensitivity);
}

void updateBox() {
  if (controlsHidden) {
    boxW = 44;
    boxH = 42;
  } else {
    boxW = 230;
    boxH = 181;
  }
  boxX = width - boxW - 10;

  settingsBtnX = boxX + boxW - 36;
  settingsBtnY = boxY + 8;
  if (settingsBtn != null) {
    settingsBtn.x = settingsBtnX;
    settingsBtn.y = settingsBtnY;
  }

  panelX = width - panelW - 10;
  panelY = boxY + boxH + 8;
  trackY = panelY + 58;
  themeY = panelY + 84;
  if (themeBtn != null) {
    themeBtn.x = themeX;
    themeBtn.y = themeY;
  }
}

void drawControls() {
  stroke(lineColor);
  strokeWeight(1);
  fill(panelColor);
  rect(boxX, boxY, boxW, boxH, 8);

  if (controlsHidden == false) {
    fill(textColor);
    textAlign(LEFT, TOP);
    textSize(14);
    text("Controls", boxX + 12, boxY + 10);

    textSize(12);
    text("Left click:  use selected tool", boxX + 12, boxY + 36);
    text("Right click:  erase", boxX + 12, boxY + 54);
    text("Scroll wheel:  tool thickness", boxX + 12, boxY + 72);
    text("Up / Down or + / -:  tool thickness", boxX + 12, boxY + 90);
    text("P / E / F:  pencil / eraser / fill", boxX + 12, boxY + 108);
    text("Top center button:  pick a color", boxX + 12, boxY + 126);
    text("C:  clear canvas", boxX + 12, boxY + 144);
    text("H:  hide controls", boxX + 12, boxY + 162);
  }

  drawSettingsButton();
}

void keyPressed() {
  // End screen restart shortcut
  if (screen == 'e' && (key == 'r' || key == 'R')) {
    startNewSession();
    return;
  }

  // Only allow drawing shortcuts while on the play screen
  if (screen != 'p') {
    return;
  }

  if (key == 'c' || key == 'C') {
    clearCanvas();
    strokeCount = 0;
  }

  if (key == 'h' || key == 'H') {
    controlsHidden = !controlsHidden;
    updateBox();
  }

  if (key == 'p' || key == 'P') {
    currentTool = PENCIL;
  }
  if (key == 'e' || key == 'E') {
    currentTool = ERASER;
  }
  if (key == 'f' || key == 'F') {
    currentTool = FILL;
  }

  if (keyCode == UP || key == '+' || key == '=') {
    adjustSize(1);
  }

  if (keyCode == DOWN || key == '-') {
    adjustSize(-1);
  }

  if (key == ']') {
    eraserSize = min(eraserSize + 2, 100);
  }
  if (key == '[') {
    eraserSize = max(eraserSize - 2, 2);
  }
}
