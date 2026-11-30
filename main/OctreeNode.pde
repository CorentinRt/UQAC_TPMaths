class OctreeNode{

    ArrayList<OctreeNode> children = new ArrayList<OctreeNode>();
    Vector3D minCoordinates = new Vector3D();
    Vector3D maxCoordinates = new Vector3D();

    ArrayList<SphereCollider> colliders = new ArrayList<SphereCollider>();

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

    void InsertChild(SphereCollider collider){
        if (IsLeaf()){
            colliders.add(collider);

            if (colliders.size() > COLLIDERS_PER_NODE){
                SubdivideNode();
            }
        }
        else{
            SendColliderToConcernedNodes(collider);
        }
    }

    void SubdivideNode(){
        children = new ArrayList<OctreeNode>(8);

        for (int i = 0; i < colliders.size(); ++i){
            SphereCollider collider = colliders.get(i);

            if (collider == null)
                continue;

            SendColliderToConcernedNodes(collider);
        }
    }

    void SendColliderToConcernedNodes(SphereCollider collider){
        ArrayList<OctreeNode> concernedNodes = GetConcernedNodes(collider);

        for (int i = 0; i < concernedNodes.size(); ++i){
            OctreeNode node = concernedNodes.get(i);

            if (node == null)
                continue;

            node.InsertChild(collider);
        }
    }

    void ClearChildren(){
        children.clear();
    }

    ArrayList<OctreeNode> GetConcernedNodes(SphereCollider collider){
        ArrayList<OctreeNode> resultNodes = new ArrayList<OctreeNode>();

        if (children == null || collider == null)
            return null;

        for (int i = 0; i < children.size(); ++i){
            OctreeNode currentNode = children.get(i);

            if (collider.owner.position.x < currentNode.minCoordinates.x || collider.owner.position.y < currentNode.minCoordinates.y)
                continue;

            if (collider.owner.position.x > currentNode.maxCoordinates.x || collider.owner.position.y > currentNode.maxCoordinates.y)
                continue;

            resultNodes.add(currentNode);
        }

        return resultNodes;
    }
}