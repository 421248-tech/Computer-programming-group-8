// Connor DeWeerd

int PENCIL = 0;
int ERASER = 1;
int FILL = 2;
int numTools = 3;
int currentTool = PENCIL;

PImage pencilImg;
PImage eraserImg;
PImage bucketImg;

color[] palette = {
  color(0), color(230, 40, 40), color(255, 140, 0), color(255, 210, 0),
  color(40, 170, 70), color(40, 100, 230), color(75, 0, 130), color(150, 64, 200)
};
color currentColor = color(0);
boolean showPalette = false;

int toolbarX = 10;
int toolbarY = 10;
int toolBtnSize = 40;
int toolBtnX = 18;
int toolbarW = 56;
int toolbarH = 208;
int saveBtnX = 18;
int saveBtnY = 162;

int paletteBtnX = 372;
int paletteBtnY = 10;
int paletteBtnW = 56;
int paletteBtnH = 30;
int swatchSize = 28;
int swatchY = 56;
int palettePanelX = 252;
int palettePanelY = 48;
int palettePanelW = 296;
int palettePanelH = 44;

ArrayList<Button> toolBtns = new ArrayList<Button>();

int toolBtnY(int i) {
  return toolbarY + 8 + i * 48;
}

void initToolButtons() {
  toolBtns.clear();
  for (int i = 0; i < numTools; i++) {
    Button b = new Button(toolBtnX, toolBtnY(i), toolBtnSize, toolBtnSize, "", 6, 12);
    toolBtns.add(b);
    allButtons.add(b);
  }
}

void drawToolbar() {
  stroke(lineColor);
  strokeWeight(1);
  fill(panelColor);
  rect(toolbarX, toolbarY, toolbarW, toolbarH, 8);

  for (int i = 0; i < toolBtns.size(); i++) {
    Button b = toolBtns.get(i);
    b.display(currentTool == i);

    int bx = int(b.x);
    int by = int(b.y);
    if (i == PENCIL) {
      image(pencilImg, bx + 4, by + 4, 32, 32);
    }
    if (i == ERASER) {
      image(eraserImg, bx + 4, by + 4, 32, 32);
    }
    if (i == FILL) {
      image(bucketImg, bx + 4, by + 4, 32, 32);
    }
  }

  saveBtn.display(false);

  // Floppy disk icon
  int ix = saveBtnX + 9;
  int iy = saveBtnY + 9;
  stroke(textColor);
  strokeWeight(1.5);
  noFill();
  rect(ix, iy, 22, 22, 2);       // Outer disk
  rect(ix + 5, iy, 12, 8);       // Top metal shutter
  rect(ix + 4, iy + 12, 14, 10); // Bottom label area
}

void floodFill(int startX, int startY) {
  if (startX < 0 || startX >= width || startY < 0 || startY >= height) {
    return;
  }

  canvas.beginDraw();
  canvas.loadPixels();

  color target = canvas.pixels[startY * width + startX];

  if (target != currentColor) {
    int[] listX = new int[width * height];
    int[] listY = new int[width * height];
    int count = 0;

    int[] dx = {1, -1, 0, 0};
    int[] dy = {0, 0, 1, -1};

    canvas.pixels[startY * width + startX] = currentColor;
    listX[count] = startX;
    listY[count] = startY;
    count++;

    while (count > 0) {
      count--;
      int x = listX[count];
      int y = listY[count];

      for (int i = 0; i < 4; i++) {
        int nx = x + dx[i];
        int ny = y + dy[i];

        if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
          if (canvas.pixels[ny * width + nx] == target) {
            canvas.pixels[ny * width + nx] = currentColor;
            listX[count] = nx;
            listY[count] = ny;
            count++;
          }
        }
      }
    }
  }

  canvas.updatePixels();
  canvas.endDraw();
}

int swatchX(int i) {
  return palettePanelX + 8 + i * 36;
}

void drawColorButton() {
  paletteBtn.display(showPalette);

  stroke(lineColor);
  fill(currentColor);
  rect(paletteBtnX + 8, paletteBtnY + 7, 24, 16, 3);

  noStroke();
  fill(textColor);
  triangle(paletteBtnX + 38, paletteBtnY + 12, paletteBtnX + 48, paletteBtnY + 12, paletteBtnX + 43, paletteBtnY + 19);
}

void drawPalette() {
  stroke(lineColor);
  strokeWeight(1);
  fill(panelColor);
  rect(palettePanelX, palettePanelY, palettePanelW, palettePanelH, 8);

  for (int i = 0; i < palette.length; i++) {
    if (palette[i] == currentColor) {
      stroke(textColor);
      strokeWeight(3);
    } else {
      stroke(lineColor);
      strokeWeight(1);
    }
    fill(palette[i]);
    rect(swatchX(i), swatchY, swatchSize, swatchSize, 5);
  }
}
