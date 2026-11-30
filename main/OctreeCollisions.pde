class OctreeCollision implements IUpdatable{

    OctreeNode rootNode;

    Vector3D minCoordinates = new Vector3D();
    Vector3D maxCoordinates = new Vector3D();

    int maxDepth = 2;

    ArrayList<RigidBody> allRigidbodies = new ArrayList<RigidBody>();

    OctreeCollision(Vector3D minCoordinates, Vector3D maxCoordinates, int maxDepth){
        this.minCoordinates = minCoordinates;
        this.maxCoordinates = maxCoordinates;

        rootNode = new OctreeNode(minCoordinates, maxCoordinates, maxDepth, 0);

        this.maxDepth = maxDepth;
    }

    void UpdateOctree(ArrayList<RigidBody> rigidbodies){
        if (rigidbodies == null)
            return;

        for (int i = 0; i < rigidbodies.size(); ++i){
            
            RigidBody rigidbody = rigidbodies.get(i);

            if (rigidbody == null)
                continue;

            rootNode.InsertChild(rigidbody);
        }
    }

    void RegisterToOctree(RigidBody rigidbody){
        if (rigidbody == null)
            return;

        allRigidbodies.add(rigidbody);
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

        rootNode = new OctreeNode(minCoordinates, maxCoordinates, maxDepth, 0);
        UpdateOctree(allRigidbodies);
    }
}