class OctreeCollision{

    OctreeNode rootNode;

    int maxDepth = 5;

    OctreeCollision(Vector3D minCoordinates, Vector3D maxCoordinates, int maxDepth){
        rootNode = new OctreeNode(minCoordinates, maxCoordinates, maxDepth, 0);

        this.maxDepth = maxDepth;
    }

    void InsertColliders(ArrayList<SphereCollider> colliders){
        for (int i = 0; i < colliders.size(); ++i){
            
            SphereCollider collider = colliders.get(i);

            if (collider == null)
                continue;

            rootNode.InsertChild(collider);
        }
    }
}