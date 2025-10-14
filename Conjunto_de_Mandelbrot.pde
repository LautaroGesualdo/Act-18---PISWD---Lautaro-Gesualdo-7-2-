// Conjunto de Mandelbrot optimizado con zoom, arrastre y modo explorador
// Controles: Click+Arrastrar, Rueda para zoom, P colores, A explorador, V resetear

float centerX = -0.5;
float centerY = 0;
float zoom = 1;
int maxIterations = 100;
int colorPalette = 0;
boolean explorerMode = false;

// Variables para arrastrar
boolean dragging = false;
float dragStartX, dragStartY;
float dragCenterX, dragCenterY;

// Variables para modo explorador
float explorerZoom = 1;
float targetExplorerZoom = 1;
int explorerIterations = 100;
float explorerCenterX = -0.5;
float explorerCenterY = 0;
int explorerFrameCount = 0;
int currentZone = 0;

// Zonas del modo explorador
float[][] explorerZones = {
  {-0.5, 0, 3},
  {-0.7, 0.1, 15},
  {0.285, 0.01, 80},
  {-0.16, 1.04, 50},
  {-0.7269, 0.1889, 120},
  {-0.7453, 0.1127, 200},
  {-0.5, -0.6, 25},
  {-0.235125, 0.827215, 150}
};

void setup() {
  size(800, 800);
  colorMode(HSB, 255);
  noLoop();
}

void draw() {
  background(0);

  if (explorerMode) {
    explorerFrameCount++;

    explorerCenterX = lerp(explorerCenterX, explorerZones[currentZone][0], 0.015);
    explorerCenterY = lerp(explorerCenterY, explorerZones[currentZone][1], 0.015);
    explorerZoom = lerp(explorerZoom, targetExplorerZoom, 0.01);

    if (abs(explorerZoom - targetExplorerZoom) < targetExplorerZoom * 0.15) {
      currentZone = (currentZone + 1) % explorerZones.length;
      targetExplorerZoom = explorerZones[currentZone][2];
      explorerZoom = 1;
      explorerCenterX = explorerZones[currentZone][0];
      explorerCenterY = explorerZones[currentZone][1];
    }

    explorerIterations = 100 + (int)(80 * abs(sin(explorerFrameCount * 0.015)));
    if (explorerIterations < 80) explorerIterations = 80;

    if (explorerFrameCount % 600 == 0) {
      colorPalette = (colorPalette + 1) % 3;
    }

    drawMandelbrot(explorerCenterX, explorerCenterY, explorerZoom, explorerIterations, true);
  } else {
    noLoop();
    drawMandelbrot(centerX, centerY, zoom, maxIterations, false);
  }

  displayInfo();
}

void drawMandelbrot(float cx, float cy, float z, int maxIter, boolean animated) {
  loadPixels();
  float w = 4.0 / z;
  float h = (w * height) / width;
  float xmin = cx - w / 2.0;
  float ymin = cy - h / 2.0;

  for (int x = 0; x < width; x++) {
    for (int y = 0; y < height; y++) {
      float a = map(x, 0, width, xmin, xmin + w);
      float b = map(y, 0, height, ymin, ymin + h);
      float ca = a;
      float cb = b;
      int n = 0;

      while (n < maxIter) {
        float aa = a * a - b * b;
        float bb = 2 * a * b;
        a = aa + ca;
        b = bb + cb;
        if (abs(a + b) > 16) break;
        n++;
      }

      int pix = x + y * width;
      pixels[pix] = (n == maxIter) ? color(0) : getColor(n, maxIter, animated);
    }
  }
  updatePixels();
}

color getColor(int n, int maxIter, boolean animated) {
  float t = (float)n / maxIter;
  float shift = animated ? (sin(explorerFrameCount * 0.015) * 50) : 0;

  switch (colorPalette) {
    case 0: // Gradiente arcoíris suave
      return color((t * 255 + shift) % 255, 255, map(n, 0, maxIter, 150, 255));

    case 1: // Tonos fríos (azules y violetas)
      return color((180 + t * 75 + shift) % 255, 200, map(n, 0, maxIter, 150, 255));

    case 2: // Tonos cálidos (rojos, naranjas, amarillos)
      return color((t * 80 + shift) % 255, 255, map(n, 0, maxIter, 180, 255));

    default:
      return color((t * 255) % 255, 255, 255);
  }
}

void displayInfo() {
  fill(255);
  stroke(0);
  strokeWeight(2);
  int infoHeight = 150;
  rect(0, height - infoHeight, 340, infoHeight);
  fill(0);
  noStroke();
  textAlign(LEFT);
  textSize(14);
  float baseY = height - infoHeight + 20;
  text("Click+Arrastrar: Mover vista", 10, baseY);
  text("Rueda Mouse: Zoom", 10, baseY + 20);
  text("P: Cambiar paleta", 10, baseY + 40);
  text("A: Modo automático " + (explorerMode ? "ON ✨" : "OFF"), 10, baseY + 60);
  text("V: Resetear vista", 10, baseY + 80);
  String[] paletteNames = {"Arcoíris", "Fríos", "Cálidos"};
  text("Paleta: " + paletteNames[colorPalette], 10, baseY + 100);
}

// === Interacción ===

void mousePressed() {
  if (!explorerMode) {
    dragging = true;
    dragStartX = mouseX;
    dragStartY = mouseY;
    dragCenterX = centerX;
    dragCenterY = centerY;
  }
}

void mouseReleased() {
  dragging = false;
}

void mouseDragged() {
  if (dragging && !explorerMode) {
    float dx = mouseX - dragStartX;
    float dy = mouseY - dragStartY;
    float w = 4.0 / zoom;
    float h = (w * height) / width;
    centerX = dragCenterX - dx * w / width;
    centerY = dragCenterY - dy * h / height;
    redraw();
  }
}

void mouseWheel(MouseEvent event) {
  if (!explorerMode) {
    float e = event.getCount();
    float zoomFactor = 1.2;
    float w = 4.0 / zoom;
    float h = (w * height) / width;
    float xmin = centerX - w / 2.0;
    float ymin = centerY - h / 2.0;
    float mx = map(mouseX, 0, width, xmin, xmin + w);
    float my = map(mouseY, 0, height, ymin, ymin + h);

    if (e < 0) {
      float newZoom = zoom * zoomFactor;
      centerX += (mx - centerX) * (1 - zoom / newZoom);
      centerY += (my - centerY) * (1 - zoom / newZoom);
      zoom = newZoom;
      maxIterations = min(maxIterations + 10, 500);
    } else {
      zoom /= zoomFactor;
      if (zoom < 1) zoom = 1;
      if (zoom < 10) maxIterations = 100;
      else if (zoom < 50) maxIterations = 200;
    }
    redraw();
  }
}

void keyPressed() {
  if (key == 'p' || key == 'P') {
    colorPalette = (colorPalette + 1) % 3;
    redraw();
  } else if (key == 'v' || key == 'V') {
    centerX = -0.5;
    centerY = 0;
    zoom = 1;
    maxIterations = 100;
    explorerMode = false;
    redraw();
  } else if (key == 'a' || key == 'A') {
    explorerMode = !explorerMode;
    if (explorerMode) {
      explorerZoom = 1;
      targetExplorerZoom = explorerZones[0][2];
      explorerIterations = 100;
      explorerCenterX = explorerZones[0][0];
      explorerCenterY = explorerZones[0][1];
      explorerFrameCount = 0;
      currentZone = 0;
      loop();
    } else {
      noLoop();
      redraw();
    }
  }
}
