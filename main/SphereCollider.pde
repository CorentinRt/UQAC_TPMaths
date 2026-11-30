class SphereCollider {
    float radius;
    Particle owner;

    boolean isTrigger = false;

    SphereCollider(Particle owner, float radius){
        this.radius = radius;
        this.owner = owner;
        collisionManager.AddCollider(this);
    }

    SphereCollider(Particle owner, float radius, boolean isTrigger){
        this(owner, radius);

        this.isTrigger = isTrigger;
    }

    public void finalize(){
        collisionManager.RemoveCollider(this);
    }

    void SetRadius(float radius){
        this.radius = radius;
    }
}