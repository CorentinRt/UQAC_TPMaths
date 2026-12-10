class ChambouleToutManager {
    // ----- FIELDS ----- //
    ArrayList<ChambouleTout> chambouleTouts = new ArrayList<ChambouleTout>();

    ArrayList<Vector3D> setupPos = new ArrayList<Vector3D>();

    float scoreMinPosY = 0;
    // ----- FIELDS ----- //

    void SetupChambouleTout(float scoreMinPosY, ArrayList<Vector3D> setupPos, float rbInitialMass, float rbCollisionMass, float width, float height, float depth)
    {
        this.scoreMinPosY = scoreMinPosY;
        this.setupPos = setupPos;

        for (int i = 0; i < setupPos.size(); i++)
        {
            ChambouleTout ct = new ChambouleTout(rbInitialMass, rbCollisionMass, setupPos.get(i));
            ct.SetBox(width, height, depth);
            chambouleTouts.add(ct);
        }
    }

    void ResetChambouleTout() 
    {
        // Destroy all
        for (int i = 0; i < chambouleTouts.size(); i++)
        {
            ChambouleTout ct = chambouleTouts.get(i);

            if (ct == null)
                continue;

            ct.DestroyParticle(); // todo: destroy rb ? 
        }
    }
}