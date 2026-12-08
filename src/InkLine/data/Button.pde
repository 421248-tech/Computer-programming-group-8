class Button {
  float x, y, w, h;
  String label;
  float cornerRadius;
  int textSizeVal;

  Button(float x, float y, float w, float h, String label, float cornerRadius, int textSizeVal) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.label = label;
    this.cornerRadius = cornerRadius;
    this.textSizeVal = textSizeVal;
  }

  void display(boolean isActive) {
    stroke(lineColor);
    strokeWeight(1);
    if (isActive) {
      fill(activeColor);
    } else if (isMouseOver()) {
      fill(hoverColor);
    } else {
      fill(buttonColor);
    }
    rect(x, y, w, h, cornerRadius);

    if (label.length() > 0) {
      fill(textColor);
      textAlign(CENTER, CENTER);
      textSize(textSizeVal);
      text(label, x + w / 2, y + h / 2);
      textAlign(LEFT, TOP);
    }
  }

  // Uses dist() from button center plus bounds check for collision detection
  boolean isMouseOver() {
    float cx = x + w / 2;
    float cy = y + h / 2;
    float r = min(w, h) / 2;
    return dist(mouseX, mouseY, cx, cy) <= r ||
           (mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h);
  }
}
