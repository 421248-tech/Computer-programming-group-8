// Connor DeWeerd

class Button {
  float x;
  float y;
  float w;
  float h;
  String label;
  float cornerRadius;
  int textSizeVal;

  Button(float tempX, float tempY, float tempW, float tempH, String tempLabel, float tempRadius, int tempTextSize) {
    x = tempX;
    y = tempY;
    w = tempW;
    h = tempH;
    label = tempLabel;
    cornerRadius = tempRadius;
    textSizeVal = tempTextSize;
  }

  void display(boolean isActive) {
    stroke(lineColor);
    strokeWeight(1);

    if (isActive == true) {
      fill(activeColor);
    } else if (isMouseOver() == true) {
      fill(hoverColor);
    } else {
      fill(buttonColor);
    }

    rect(x, y, w, h, cornerRadius);

    // Only draw text if the button has a label
    if (label.equals("") == false) {
      fill(textColor);
      textAlign(CENTER, CENTER);
      textSize(textSizeVal);
      text(label, x + w / 2, y + h / 2);
      textAlign(LEFT, TOP);
    }
  }

  // Check if mouse is touching or inside the button
  boolean isMouseOver() {
    float centerX = x + w / 2;
    float centerY = y + h / 2;
    float r = min(w, h) / 2;

    if (dist(mouseX, mouseY, centerX, centerY) <= r) {
      return true;
    }

    if (mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h) {
      return true;
    } else {
      return false;
    }
  }
}
