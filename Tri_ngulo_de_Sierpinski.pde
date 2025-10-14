int depth = 5;         // Nivel inicial de recursión
float angle = 0;       // Ángulo para rotación animada
boolean rotating = true; // Control de animación
PVector p1, p2, p3;    // Vértices principales
float triangleHeight;

void setup() {
  size(800, 800);
  triangleHeight = sqrt(3) / 2 * width;
  p1 = new PVector(width / 2, 100);
  p2 = new PVector(100, height - 100);
  p3 = new PVector(width - 100, height - 100);
  frameRate(30);
}

void draw() {
  background(15, 10, 30);
  translate(width / 2, height / 2);
  if (rotating) {
    angle += 0.01;
  }
  rotate(angle);
  translate(-width / 2, -height / 2);
  drawTriangle(depth, p1, p2, p3);
  
  fill(255);
  textSize(18);
  textAlign(LEFT, TOP);
  text("Profundidad: " + depth + "  (Usá ↑ / ↓ para cambiar)", 20, 20);
  text("Presioná 'r' para pausar/reanudar rotación", 20, 45);
}

void drawTriangle(int depth, PVector p1, PVector p2, PVector p3) {
  if (depth == 0) {
    float c = map(p1.y, 0, height, 50, 255);
    fill((c + frameCount) % 255, 200, 255 - c);
    noStroke();
    triangle(p1.x, p1.y, p2.x, p2.y, p3.x, p3.y);
  } else {
    PVector mid1 = new PVector((p1.x + p2.x) / 2, (p1.y + p2.y) / 2);
    PVector mid2 = new PVector((p2.x + p3.x) / 2, (p2.y + p3.y) / 2);
    PVector mid3 = new PVector((p1.x + p3.x) / 2, (p1.y + p3.y) / 2);
    drawTriangle(depth - 1, p1, mid1, mid3);
    drawTriangle(depth - 1, mid1, p2, mid2);
    drawTriangle(depth - 1, mid3, mid2, p3);
  }
}

void keyPressed() {
  if (keyCode == UP && depth < 9) depth++;
  if (keyCode == DOWN && depth > 1) depth--;
  if (key == 'r' || key == 'R') rotating = !rotating;
}
