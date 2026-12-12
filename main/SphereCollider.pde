class SphereCollider {
    float radius;
    Particle owner;

    boolean isTrigger = false;

    SphereCollider(Particle owner, float radius){
        this.radius = radius;
        this.owner = owner;
    }
    SphereCollider(Particle owner, float radius, boolean isTrigger){
        this(owner, radius);
        this.isTrigger = isTrigger;
    }


    void SetRadius(float radius){
        this.radius = radius;
    }

    void Draw(color c){

        pushMatrix();
        stroke(c);
        strokeWeight(0.3f);
        noFill();
        Vector3D position = owner.GetGeometricCenter();
        translate(position.x * pixelsPerMeter, position.y * pixelsPerMeter, position.z * pixelsPerMeter);
        sphere(radius * pixelsPerMeter);
        popMatrix(); //Reset translation for futur Draws
    }

    boolean Intersects(SphereCollider other)
    {
        Vector3D center = owner.GetGeometricCenter();
        Vector3D otherCenter = other.owner.GetGeometricCenter();
        float dx = center.x - otherCenter.x;
        float dy = center.y - otherCenter.y;
        float dz = center.z - otherCenter.z;
        float r = radius + other.radius;

        return dx * dx + dy * dy + dz * dz <= r * r;
    }
}   