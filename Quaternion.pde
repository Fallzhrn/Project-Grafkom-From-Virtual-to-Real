class Quaternion {
  // Deklarasi EPSILON ditambahkan
  final float EPSILON = 1.0e-6f;
  float w = 1.0;
  float x = 0.0;
  float y = 0.0;
  float z = 0.0;

  void mult(Quaternion b) {
    Quaternion res = new Quaternion();
    res.w = this.w * b.w - this.x * b.x - this.y * b.y - this.z * b.z;
    res.x = this.w * b.x + this.x * b.w + this.y * b.z - this.z * b.y;
    res.y = this.w * b.y - this.x * b.z + this.y * b.w + this.z * b.x;
    res.z = this.w * b.z + this.x * b.y - this.y * b.x + this.z * b.w;
    set(res);
  }
  
  void set(PVector cross, float dot) {
    this.x = cross.x;
    this.y = cross.y;
    this.z = cross.z;
    this.w = dot;
  }
  
  void set(Quaternion in) {
    this.w = in.w;
    this.x = in.x;
    this.y = in.y;
    this.z = in.z;
  }

  float[] matrix() {  
    float[] res = new float[4];
    float sa = (float) Math.sqrt(1.0f - w * w);
    if (sa < EPSILON) { 
      sa = 1.0f;
    }
    res[0] = (float) Math.acos(w) * 2.0f;
    res[1] = x / sa;
    res[2] = y / sa;
    res[3] = z / sa;
    return res;
  }
}
