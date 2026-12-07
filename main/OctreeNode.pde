class OctreeNode{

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
    }

    boolean IsLeaf(){
        return children == null || children.size() <= 0;
    }

    ArrayList<OctreeNode> GetLeaf(){
        ArrayList<OctreeNode> newList = new ArrayList<OctreeNode>();

        if (this.IsLeaf()){
            newList.add(this); 
            return newList;
        }
        for (OctreeNode child : children){
            newList.addAll(child.GetLeaf());
        }

        return newList;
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

        Vector3D tempVector;

        tempVector = minCoordinates;
        OctreeNode node1 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);

        tempVector = minCoordinates.Add(new Vector3D(size.x, 0, 0));
        OctreeNode node2 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);

        tempVector = minCoordinates.Add(new Vector3D(0, size.y, 0));
        OctreeNode node3 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);

        tempVector = minCoordinates.Add(new Vector3D(size.x, size.y, 0));
        OctreeNode node4 = new OctreeNode( tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);

        tempVector = minCoordinates.Add(new Vector3D(0, 0, size.z));
        OctreeNode node5 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);

        tempVector = minCoordinates.Add(new Vector3D(size.x, 0, size.z));
        OctreeNode node6 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);

        tempVector = minCoordinates.Add(new Vector3D(0, size.y, size.z));
        OctreeNode node7 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);

        tempVector = minCoordinates.Add(size);
        OctreeNode node8 = new OctreeNode(tempVector, tempVector.Add(size), maxDepth, currentDepth + 1);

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

        if (IsLeaf() || rigidbody == null)
            return resultNodes;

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

    void Draw(){
        float sizeX = maxCoordinates.x - minCoordinates.x;
        float sizeY = maxCoordinates.y - minCoordinates.y;
        float sizeZ = maxCoordinates.z - minCoordinates.z;

        float centerX = (maxCoordinates.x + minCoordinates.x) * 0.5f;
        float centerY = (maxCoordinates.y + minCoordinates.y) * 0.5f;
        float centerZ = (maxCoordinates.z + minCoordinates.z) * 0.5f;


        pushMatrix();
        stroke(4);

        noFill();

        translate(centerX * pixelsPerMeter, centerY * pixelsPerMeter, centerZ * pixelsPerMeter);

        box(sizeX * pixelsPerMeter, sizeY * pixelsPerMeter, sizeZ * pixelsPerMeter);

        popMatrix();

        if (!IsLeaf()) {

            for (int i = 0; i < children.size(); ++i) {

                OctreeNode node = children.get(i);

                if (node != null){
                    node.Draw();
                }
            }
        }
    }
}