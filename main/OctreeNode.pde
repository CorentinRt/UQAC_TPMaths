class OctreeNode implements IUpdatable{

    ArrayList<OctreeNode> children = new ArrayList<OctreeNode>();
    Vector3D minCoordinates = new Vector3D();
    Vector3D maxCoordinates = new Vector3D();

    ArrayList<RigidBody> rigidbodies = new ArrayList<RigidBody>();

    int currentDepth = 0;
    int maxDepth = 5;

    int COLLIDERS_PER_NODE = 2;

    OctreeNode(Vector3D minCoordinates, Vector3D maxCoordinates, int maxDepth, int currentDepth){
        this.minCoordinates = minCoordinates;
        this.maxCoordinates = maxCoordinates;

        this.currentDepth = currentDepth;
        this.maxDepth = maxDepth;

        RegisterNodeToUpdatable();
    }

    void RegisterNodeToUpdatable(){
        updateManager.Register(this);
    }

    void UnregisterNodeFromUpdatable(){
        updateManager.Unregister(this);
    }

    boolean IsLeaf(){
        return children == null || children.size() <= 0;
    }

    void InsertChild(RigidBody rigidbody){
        if (IsLeaf()){
            rigidbodies.add(rigidbody);

            if (currentDepth < maxDepth && rigidbodies.size() > COLLIDERS_PER_NODE){
                SubdivideNode();
            }
        }
        else{
            SendColliderToConcernedNodes(rigidbody);
        }
    }

    void SubdivideNode(){
        children = new ArrayList<OctreeNode>();

        Vector3D size = maxCoordinates.Substract(minCoordinates).MultiplyByScalar(0.5f);

        OctreeNode node1 = new OctreeNode(minCoordinates, minCoordinates.Add(size), maxDepth, currentDepth + 1);
        Vector3D tempVector = minCoordinates.Add(new Vector3D(size.x, 0, 0));
        OctreeNode node2 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);
        tempVector = minCoordinates.Add(new Vector3D(0, size.y, 0));
        OctreeNode node3 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);
        tempVector = minCoordinates.Add(new Vector3D(size.x, 0, 0));
        OctreeNode node4 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);
        
        tempVector = minCoordinates.Add(new Vector3D(size.x, size.y, 0));
        OctreeNode node5 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);
        tempVector = minCoordinates.Add(new Vector3D(0, size.y, size.z));
        OctreeNode node6 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);
        tempVector = minCoordinates.Add(new Vector3D(size.x, 0, size.z));
        OctreeNode node7 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);
        OctreeNode node8 = new OctreeNode(minCoordinates.Add(size), minCoordinates.Add(size.MultiplyByScalar(2f)), maxDepth, currentDepth + 1);

        children.add(node1);
        children.add(node2);
        children.add(node3);
        children.add(node4);
        children.add(node5);
        children.add(node6);
        children.add(node7);
        children.add(node8);

        for (int i = 0; i < rigidbodies.size(); ++i){
            RigidBody rigidbody = rigidbodies.get(i);

            if (rigidbody == null)
                continue;

            SendColliderToConcernedNodes(rigidbody);
        }

        rigidbodies.clear();
    }

    void SendColliderToConcernedNodes(RigidBody rigidbody){
        ArrayList<OctreeNode> concernedNodes = GetConcernedNodes(rigidbody);

        for (int i = 0; i < concernedNodes.size(); ++i){
            OctreeNode node = concernedNodes.get(i);

            if (node == null)
                continue;

            node.InsertChild(rigidbody);
        }
    }

    void ClearChildren(){
        UnregisterNodeFromUpdatable();

        if (children == null || children.size() <= 0)
            return;

        for (int i = 0; i < children.size(); ++i){
            OctreeNode node = children.get(i);

            if (node == null)
                continue;

            node.ClearChildren();
        }

        rigidbodies.clear();
        children.clear();
    }

    ArrayList<OctreeNode> GetConcernedNodes(RigidBody rigidbody){
        ArrayList<OctreeNode> resultNodes = new ArrayList<OctreeNode>();

        if (children == null || rigidbody == null)
            return null;

        for (int i = 0; i < children.size(); ++i){
            OctreeNode currentNode = children.get(i);

            if (DoesBoundingVolumeIntersectNode(rigidbody, currentNode))
                resultNodes.add(currentNode);
        }

        return resultNodes;
    }

    boolean DoesBoundingVolumeIntersectNode(RigidBody rb, OctreeNode node){
        float radius = rb.boundingVolume.radius;

            Vector3D min = rb.position.Substract(new Vector3D(radius, radius, radius));

        Vector3D max = rb.position.Add(new Vector3D(radius, radius, radius));

        if (min.x <= node.maxCoordinates.x && max.x >= node.minCoordinates.x 
            && min.y <= node.maxCoordinates.y && max.y >= node.minCoordinates.y 
            && min.z <= node.maxCoordinates.z && max.z >= node.minCoordinates.z
        )
            return true;

        return false;
    }

    void Update(float deltaTime){

        Vector3D center = new Vector3D(maxCoordinates.Add(minCoordinates)).MultiplyByScalar(0.5f);

        Draw(center, maxCoordinates.x - minCoordinates.x);
    }

    void Draw(Vector3D positionToDraw, float size){
        pushMatrix();
        stroke(4);

        noFill();

        translate((positionToDraw.x) * pixelsPerMeter, (positionToDraw.y) * pixelsPerMeter, (positionToDraw.z) * pixelsPerMeter);

        box(size * pixelsPerMeter, size * pixelsPerMeter, size * pixelsPerMeter);

        popMatrix();
    }
}