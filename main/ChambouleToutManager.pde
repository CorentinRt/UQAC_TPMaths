class ChambouleToutManager implements IUpdatable {
    // ----- FIELDS ----- //
    ArrayList<RigidBody> ridigbodies = new ArrayList<RigidBody>();

    ArrayList<Vector3D> setupPos = new ArrayList<Vector3D>();

    float scoreMinPosY = 0;
    // ----- FIELDS ----- //

    void SetupChambouleTout(float scoreMinPosY, ArrayList<Vector3D> setupPos, float rbMass, float width, float height, float depth)
    {
        this.scoreMinPosY = scoreMinPosY;
        this.setupPos = setupPos;

        for (int i = 0; i < setupPos.size(); i++)
        {
            RigidBody rb = new RigidBody(rbMass, setupPos.get(i));
            rb.SetBox(width, height, depth);
            ridigbodies.add(rb);
        }
    }

    void ResetChambouleTout() 
    {
        for (int i = 0; i < ridigbodies.size(); i++)
        {
            RigidBody rb = ridigbodies.get(i);

            if (rb == null)
                continue;

            rb.DestroyParticle(); // todo: destroy rb ? 
        }
    }

    void Update(float deltaTime) 
    {
        // Check y pour score
        for (int i = 0; i < ridigbodies.size(); i++)
        {
            RigidBody rb = ridigbodies.get(i);
            
            if (rb == null)
                continue;

            if (rb.position.y < scoreMinPosY)
            {
                gameManager.AddScore(1);
                rb.DestroyParticle(); // todo: destroy rb ?
            }
        }
    }
}