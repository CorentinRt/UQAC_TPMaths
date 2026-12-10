class ChambouleTout extends RigidBody{

    // ----- FIELDS ----- //
    float massOnCollision = 10;
    boolean hasCollided = false;
    // ----- FIELDS ----- //

    ChambouleTout(float initialMass, float massOnCollision, Vector3D position)
    {
        super(initialMass, position);

        this.massOnCollision = massOnCollision;
    }

    void Update(float deltaTime)
    {
        super.Update(deltaTime);
    }

    void NotifyCollision()
    {
        if (hasCollided)
            return;

        hasCollided = true;

        this.mass = massOnCollision;
        gameManager.AddScore(1);
    }
}