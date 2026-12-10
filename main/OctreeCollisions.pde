class OctreeCollision implements IUpdatable{

    OctreeNode rootNode;

    Vector3D origin = new Vector3D();
    Vector3D minCoordinates = new Vector3D();
    Vector3D maxCoordinates = new Vector3D();

    int maxDepth = 3;

    ArrayList<RigidBody> allRigidbodies = new ArrayList<RigidBody>();

    boolean bDrawOctree = false;

    OctreeCollision(Vector3D origin, Vector3D minCoordinates, Vector3D maxCoordinates, int maxDepth){
        this.origin = origin;
        this.minCoordinates = minCoordinates;
        this.maxCoordinates = maxCoordinates;

        rootNode = new OctreeNode(origin.Add(minCoordinates), origin.Add(maxCoordinates), maxDepth, 0);

        this.maxDepth = maxDepth;
    }

    void SetDrawOctree(boolean newValue){
        bDrawOctree = newValue;
    }

    void ToggleDrawOctree(){
        SetDrawOctree(!bDrawOctree);
    }

    void UpdateOctree(ArrayList<RigidBody> rigidbodies){
        if (rigidbodies == null)
            return;

        if (rootNode == null)
            return;

        for (int i = 0; i < rigidbodies.size(); ++i){
            
            RigidBody rigidbody = rigidbodies.get(i);

            if (rigidbody == null)
                continue;

            if (rootNode.DoesBoundingVolumeIntersectNode(rigidbody, rootNode)){
                rootNode.InsertChild(rigidbody);
            }
        }

        if (bDrawOctree){
            rootNode.Draw();
        }
    }

    void RegisterToOctree(RigidBody rigidbody){
        if (rigidbody == null)
            return;

        if (allRigidbodies.contains(rigidbody))
            return;
            
        allRigidbodies.add(rigidbody);
    }

    void UnregisterRigidBodyFromOctree(RigidBody rigidbody){
        if (rigidbody == null)
            return;

        allRigidbodies.remove(rigidbody);
    }

    void RegisterFromOctree(RigidBody rigidbody){
        if (rigidbody == null)
            return;

        allRigidbodies.remove(rigidbody);
    }

    void Update(float deltaTime){

        if (rootNode != null){
            rootNode.ClearChildren();
        }

        rootNode = new OctreeNode(origin.Add(minCoordinates), origin.Add(maxCoordinates), maxDepth, 0);
        UpdateOctree(allRigidbodies);
    }
}