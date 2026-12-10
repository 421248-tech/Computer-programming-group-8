// Ian Hundley
// Mouse and keyboard controls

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
  if (mouseButton == RIGHT || (mouseButton == LEFT && currentTool == ERASER)) {
    canvas.stroke(255);
    canvas.strokeWeight(eraserSize);
    canvas.line(pmouseX, pmouseY, mouseX, mouseY);
  }
}

void adjustSize(int change) {
  if (currentTool == ERASER || (mousePressed == true && mouseButton == RIGHT)) {
    eraserSize = constrain(eraserSize + change * 2, 2, 100);
  } else {
    penSize = constrain(penSize + change, 1, 50);
  }
}

void mousePressed() {
  // Clicks on the end screen
  if (screen == 'e') {
    if (restartBtn.isMouseOver() == true) {
      startNewSession();
    }
    return;
  }

  // Finish Drawing button
  if (finishBtn.isMouseOver() == true) {
    finalTimeSeconds = (millis() - playStartedAt) / 1000;
    screen = 'e';
    uiClick = true;
    return;
  }

  // Stop drawing behind the info bar
  if (overRect(10, 545, 360, 45) == true) {
    uiClick = true;
    return;
  }

  // Color palette button
  if (paletteBtn.isMouseOver() == true) {
    if (showPalette == true) {
      showPalette = false;
    } else {
      showPalette = true;
    }
    uiClick = true;
    return;
  }

  // Save button
  if (saveBtn.isMouseOver() == true) {
    uiClick = true;
    selectOutput("Save your drawing:", "saveCanvasToFile");
    return;
  }

  // Color swatches
  if (showPalette == true && overRect(palettePanelX, palettePanelY, palettePanelW, palettePanelH) == true) {
    uiClick = true;
    for (int i = 0; i < palette.length; i++) {
      if (overRect(swatchX(i), swatchY, swatchSize, swatchSize) == true) {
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

  // Tool buttons
  for (int i = 0; i < toolBtns.size(); i++) {
    Button currentBtn = toolBtns.get(i);
    if (currentBtn.isMouseOver() == true) {
      currentTool = i;
      uiClick = true;
      return;
    }
  }

  if (overRect(toolbarX, toolbarY, toolbarW, toolbarH) == true) {
    uiClick = true;
    return;
  }

  // Settings gear button
  if (settingsBtn.isMouseOver() == true) {
    if (showSettings == true) {
      showSettings = false;
    } else {
      showSettings = true;
    }
    uiClick = true;
    return;
  }

  // Settings box
  if (showSettings == true && overRect(panelX, panelY, panelW, panelH) == true) {
    uiClick = true;

    if (overRect(trackX1 - 10, trackY - 14, trackX2 - trackX1 + 20, 28) == true) {
      draggingSlider = true;
      updateSlider();
    }

    if (themeBtn.isMouseOver() == true) {
      if (darkMode == true) {
        darkMode = false;
        themeBtn.label = "Switch to Dark Mode";
      } else {
        darkMode = true;
        themeBtn.label = "Switch to Light Mode";
      }
      updateColors();
    }
    return;
  }

  if (overRect(boxX, boxY, boxW, boxH) == true) {
    uiClick = true;
    return;
  }

  // Add 1 to stroke count when clicking on the canvas
  strokeCount = strokeCount + 1;

  if (mouseButton == LEFT && currentTool == FILL) {
    floodFill(mouseX, mouseY);
  }
}

void mouseDragged() {
  if (draggingSlider == true) {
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
  if (controlsHidden == true) {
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
  // Press R to restart on the end screen
  if (screen == 'e' && (key == 'r' || key == 'R')) {
    startNewSession();
    return;
  }

  if (screen != 'p') {
    return;
  }

  if (key == 'c' || key == 'C') {
    clearCanvas();
    strokeCount = 0;
  }

  if (key == 'h' || key == 'H') {
    if (controlsHidden == true) {
      controlsHidden = false;
    } else {
      controlsHidden = true;
    }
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
