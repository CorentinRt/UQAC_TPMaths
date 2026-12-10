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
        translate(owner.position.x * pixelsPerMeter, owner.position.y * pixelsPerMeter, owner.position.z * pixelsPerMeter);
        sphere(radius * pixelsPerMeter);
        popMatrix(); //Reset translation for futur Draws
    }

    boolean Intersects(SphereCollider other)
    {
        Vector3D center = owner.position;
        Vector3D otherCenter = other.owner.position;
        float dx = center.x - otherCenter.x;
        float dy = center.y - otherCenter.y;
        float dz = center.z - otherCenter.z;
        float r = radius + other.radius;

        return dx * dx + dy * dy + dz * dz <= r * r;
    }

    boolean Intersexe(SphereCollider feur)
    {
        Vector3D center = owner.position;
        Vector3D otherCenter = feur.owner.position;
        float dx = center.x - otherCenter.x;
        float dy = center.y - otherCenter.y;
        float dz = center.z - otherCenter.z;
        float r = radius + feur.radius;

        return true;
    }
}   