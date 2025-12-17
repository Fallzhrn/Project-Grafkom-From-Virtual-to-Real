import controlP5.*;

ControlGroup box;
ControlP5 cp5;
Button toggleButton;

Quaternion qdown = new Quaternion();
Quaternion qnow = new Quaternion();
Quaternion qdrag = new Quaternion();
 
float radius = 200;
PVector down = new PVector();
PVector drag = new PVector();
float[][] vertx;
float[][] verty;

float v1;
float v2;
float v3;
float v4;
float v5;
float v6;

float targetHeight = 200.0; // 20cm
float targetWidth = 100.0;  // 10cm
// Ada 20 layer (index 0-19), jadi ada 19 segmen/langkah
float layerStep = targetHeight / 19.0; 
// Radius dasar di fungsi getR adalah 20, kita skala ke radius target (50)
float radiusScale = (targetWidth / 2.0) / 20.0;
// --------------------------------

void setup() {
  // Ukuran canvas
  size(800, 800, P3D); 
  setupGUI();
  vertx = new float[20][72];
  verty = new float[20][72];
}

void setupGUI() {
  cp5 = new ControlP5(this);
  toggleButton = cp5.addButton("toggleBox", 1, 0, 0, 100, 20);
  toggleButton.setLabel("Hide Menu");
  
  box = cp5.addGroup("box", 0, 0, 150);
  box.setBackgroundHeight(170);
  box.setBackgroundColor(color(0, 100));
  Slider slider =  addSlider("slider", 40, 1, 8, 5, "count");
  slider.setNumberOfTickMarks(8);
  Slider slider2 =  addSlider("slider2", 60, -10, 10, 5, "radius");
  Slider slider3 =  addSlider("slider3", 80, -2, 2, 2, "twist");
  Slider slider4 =  addSlider("slider4", 100, 0, 2, 1.5, "hcount");
  Slider slider5 =  addSlider("slider5", 120, -2, 2, 2, "phase");
  Slider slider6 =  addSlider("slider6", 140, 0, 5, 5, "hradius");

  Button exportButton = cp5.addButton("export", 1, 10, 165, 120, 15);
  exportButton.setLabel("export");
  exportButton.moveTo(box);
}

Slider addSlider(String callback, int pos, float start, float end, float value, String label) {
  Slider slider = cp5.addSlider(callback);
  slider.setPosition(10, pos);
  slider.setSize(80, 10);
  slider.setRange(start, end);
  slider.setValue(value);
  slider.setLabel(label);
  slider.moveTo(box);
  return slider;
}
  
void slider(float val) { v1 = val; }
void slider2(float val) { v2 = val; }
void slider3(float val) { v3 = val; }
void slider4(float val) { v4 = val; }
void slider5(float val) { v5 = val; }
void slider6(float val) { v6 = val; }
 
void toggleBox(int theValue) {
  if (box.isVisible()) {
    toggleButton.setLabel("Show Menu");
    box.hide();
  } else {
    toggleButton.setLabel("Hide Menu");
    box.show();
  }
}

float getR(float a, float h) {
  // Fungsi dasar tetap sama, scaling dilakukan di initPoints
  float r = v2 * sin(radians(a) * v1 + (h/15) * v3) + sin(radians(3.6*h) * v4 + v5) * v6 + 20;
  return r;
}

void initPoints() {
  for (int h = 0; h < 20; h++) {
    for (int a = 0; a < 72; a++) {
      float ang = radians(a * 5.0);
      float r = getR(a * 5.0, h * 5.0);
      
      // Terapkan skala lebar di sini
      r = r * radiusScale;

      float rawX = cos(ang);
      float rawY = sin(ang);

      float scaleToSquare = 1.0;
      if (abs(rawX) > 0.001 || abs(rawY) > 0.001) {
         scaleToSquare = 1.0 / max(abs(rawX), abs(rawY));
      }
      
      vertx[h][a] = rawX * scaleToSquare * r;
      verty[h][a] = rawY * scaleToSquare * r;
    }
  }
}
 
void draw() {
  hint(ENABLE_DEPTH_TEST);
  pushMatrix();
  background(255);
  fill(200);
  noStroke();
  
  translate(width/2, height/2); 
  scale(1.5); // Skala visual di layar (tidak mempengaruhi export)
  ambientLight(50, 50, 50);
  directionalLight(100, 95, 55, 0, 0, -10);
  pointLight(150, 150, 200, 100, -100, 200);
  
  qnow.set(qdrag);
  qnow.mult(qdown);
  
  float[] matrix = qnow.matrix();
  rotate(matrix[0], matrix[1], matrix[2], matrix[3]);
  
  // Translate agar objek tetap di tengah secara vertikal
  translate(0, -targetHeight/2, 0);
  
  initPoints();
  
  beginShape(TRIANGLE_STRIP);
  for (int h = 1; h < 20; h++) {
    for (int a = 0; a < 73; a++) {
      int aa = a % 72;
      normal(vertx[h][aa], 0, verty[h][aa]);
      // Gunakan layerStep pengganti 5.0
      vertex(vertx[h][aa], h * layerStep, verty[h][aa]);
      normal(vertx[h-1][aa], 0, verty[h-1][aa]);
      vertex(vertx[h-1][aa], (h-1) * layerStep, verty[h-1][aa]);
    }
  }
  endShape();

  beginShape(TRIANGLE_FAN);
  int h = 19;
  // Gunakan layerStep
  vertex(0, h * layerStep, 0);
  for (int a = 0; a < 73; a++) {
    int aa = a % 72;
    vertex(vertx[h][aa], h * layerStep, verty[h][aa]);
  }
  endShape();
  
  popMatrix();
  hint(DISABLE_DEPTH_TEST);
}
 
PVector mouseToSphere(float x, float y) {
  PVector v = new PVector();
  v.x = (x - width/2) / radius;
  v.y = (y - height/2) / radius;
  float mag = v.x * v.x + v.y * v.y;
  if (mag > 1.0f) {
    v.normalize();
  } else {
    v.z = sqrt(1.0f - mag);
  }
  return v;
}
 
void mousePressed() {
  if (!box.isVisible() || (mouseX > box.getWidth() || mouseY > box.getBackgroundHeight())) {
    down = mouseToSphere(mouseX, mouseY);
    qdown.set(qnow);
    qdrag = new Quaternion();
  }
}

void mouseDragged() {
  if (!box.isVisible() || (mouseX > box.getWidth() || mouseY > box.getBackgroundHeight())) {
    drag = mouseToSphere(mouseX, mouseY);
    qdrag.set(down.cross(drag), down.dot(drag));
  }
}

void export() {
  selectOutput("Export to STL", "exportCallback");
}

void exportCallback(File exportFile) {
  if (exportFile != null) {
    String filename = exportFile.getAbsolutePath();
    if (!filename.toLowerCase().endsWith(".stl")) {
      filename += ".stl";
    }
    
    TriangleSoup export = new TriangleSoup();
    // Scale 1.0 agar ukuran sesuai, menjadi 1:1
    export.scale(1.0);
    
    exportOuter(export);
    exportInner(export);
    exportBottom(export);
    exportTop(export);
    
    export.save(filename);
  }
}

void exportOuter(TriangleSoup export) {
  for (int h = 1; h < 20; h++) {
    for (int a = 0; a < 72; a++) {
      int ab = (a+1) % 72;
      // Mengganti 95 dengan targetHeight dan 5.0 dengan layerStep
      PVector p1 = new PVector(vertx[h][a], targetHeight - h * layerStep, verty[h][a]);
      PVector p2 = new PVector(vertx[h-1][a], targetHeight - (h-1) * layerStep, verty[h-1][a]);
      PVector p3 = new PVector(vertx[h][ab], targetHeight - h * layerStep, verty[h][ab]);
      PVector p4 = new PVector(vertx[h-1][ab], targetHeight - (h-1) * layerStep, verty[h-1][ab]);
      
      PVector n1 = new PVector(-(p1.x+p2.x+p3.x)/3, 0, -(p1.y+p2.y+p3.y)/3);
      n1.normalize();
      PVector n2 = new PVector(-(p2.x+p3.x+p4.x)/3, 0, -(p2.y+p3.y+p4.y)/3); 
      n2.normalize();
      
      export.add(p1, p2, p3, n1);
      export.add(p3, p2, p4, n2);
    }
  }
}

void exportInner(TriangleSoup export) {
  for (int h = 1; h < 19; h++) {
    for (int a = 0; a < 72; a++) {
      int ab = (a+1) % 72;
      // Mengganti 95 dengan targetHeight dan 5.0 dengan layerStep
      PVector p1 = new PVector(vertx[h][a] * 0.8, targetHeight - h * layerStep, verty[h][a] * 0.8);
      PVector p2 = new PVector(vertx[h-1][a] * 0.8, targetHeight - (h-1) * layerStep, verty[h-1][a] * 0.8);
      PVector p3 = new PVector(vertx[h][ab] * 0.8, targetHeight - h * layerStep, verty[h][ab] * 0.8);
      PVector p4 = new PVector(vertx[h-1][ab] * 0.8, targetHeight - (h-1) * layerStep, verty[h-1][ab] * 0.8);
      
      PVector n1 = new PVector(-(p1.x+p2.x+p3.x)/3, 0, -(p1.y+p2.y+p3.y)/3);
      n1.normalize();
      PVector n2 = new PVector(-(p2.x+p3.x+p4.x)/3, 0, -(p2.y+p3.y+p4.y)/3);
      n2.normalize();
      
      export.add(p1, p2, p3, n1);
      export.add(p3, p2, p4, n2);
    }
  }
}

void exportBottom(TriangleSoup export) {
  PVector n = new PVector(0, -1, 0);
  // Mengganti 5 dengan layerStep (posisi lantai dalam)
  PVector p1 = new PVector(0, layerStep, 0);
  for (int a = 0; a < 72; a++) {
    int ab = (a+1) % 72;
    // PERBAIKAN: Mengganti 5 dengan layerStep
    PVector p2 = new PVector(vertx[18][a]*0.8, layerStep, verty[18][a]*0.8);
    PVector p3 = new PVector(vertx[18][ab]*0.8, layerStep, verty[18][ab]*0.8);
    export.add(p1, p2, p3, n);
  }
  n = new PVector(0, 1, 0);
  p1 = new PVector(0, 0, 0);
  for (int a = 0; a < 72; a++) {    
    int ab = (a+1) % 72;
    PVector p2 = new PVector(vertx[19][a], 0, verty[19][a]);
    PVector p3 = new PVector(vertx[19][ab], 0, verty[19][ab]);
    export.add(p1, p2, p3, n);
  }
} 

void exportTop(TriangleSoup export) {
  PVector n = new PVector(0, 1, 0);
  for (int a = 0; a < 72; a++) {
    int ab = (a+1) % 72;
    // Mengganti 95 dengan targetHeight (posisi atas)
    PVector p1 = new PVector(vertx[0][a], targetHeight, verty[0][a]);
    PVector p2 = new PVector(vertx[0][a]*0.8, targetHeight, verty[0][a]*0.8);
    PVector p3 = new PVector(vertx[0][ab], targetHeight, verty[0][ab]);
    PVector p4 = new PVector(vertx[0][ab]*0.8, targetHeight, verty[0][ab]*0.8);
    export.add(p1, p2, p3, n);
    export.add(p3, p2, p4, n);
  }
}
