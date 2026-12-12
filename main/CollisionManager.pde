class CollisionManager implements IUpdatable{

    class RigidBodyPair
    {
        RigidBody a, b;
        RigidBodyPair(RigidBody a, RigidBody b) { this.a = a; this.b = b; }
    }

    float coefRestitution = 0.5;

    ArrayList<RigidBody> rigidbodies = new ArrayList<RigidBody>();

    ArrayList<Constraint> constraints = new ArrayList<Constraint>();

    void AddRigidbody(RigidBody rigidbody){
        rigidbodies.add(rigidbody);
    }

    void RemoveRigidbody(RigidBody rigidbody){
        rigidbodies.remove(rigidbody);
    }

    void AddConstraint(Constraint constraint){
        constraints.add(constraint);
    }

    void RemoveConstraint(Constraint constraint){
        constraints.remove(constraint);
    }

    void Update(float deltaTime){

        //Check Octree
        ArrayList<OctreeNode> leaves = octreeCollision.rootNode.GetLeaf();
        ArrayList<RigidBodyPair> candidatePairs = new ArrayList<RigidBodyPair>();

        for (OctreeNode node : leaves){
            ArrayList<RigidBody> rigidbodies = node.rigidbodies;
            for (int i = 0; i< rigidbodies.size(); i++){
                for (int j =  i + 1; j < rigidbodies.size(); j++){
                    if(j < rigidbodies.size()){
                        boolean intersect = rigidbodies.get(i).boundingVolume.Intersects(rigidbodies.get(j).boundingVolume);

                        if (intersect){
                            candidatePairs.add(new RigidBodyPair(rigidbodies.get(i), rigidbodies.get(j)));
                        }
                    }
                }
            }
        }

        for (int i = 0; i < candidatePairs.size(); ++i){
            RigidBodyPair pair = candidatePairs.get(i);

            if (pair == null)
                continue;

            RigidBody rigidbodyA = pair.a;
            RigidBody rigidbodyB = pair.b;

            if (rigidbodyA == null || rigidbodyB == null)
                continue;

            SphereCollider colliderA = rigidbodyA.boundingVolume;
            SphereCollider colliderB = rigidbodyB.boundingVolume;

            if (colliderA == null || colliderB == null)
                continue;

            if (rigidbodyA.boundingVolume.isTrigger || rigidbodyB.boundingVolume.isTrigger)
                continue;

            if(!IsColliding(rigidbodyA, rigidbodyB))
                continue;

            // Notify collision
            rigidbodyA.NotifyCollision();
            rigidbodyB.NotifyCollision();

            Vector3D velocityA = colliderA.owner.GetLinearVelocity();
            Vector3D velocityB = colliderB.owner.GetLinearVelocity();
            Vector3D relativeVelocity = velocityA.Substract(velocityB);
            
            Vector3D collisionNormal = (colliderB.owner.position.Substract(colliderA.owner.position)).Normalize();

            CorrectCollidingPosition(colliderA, colliderB, collisionNormal);
                
            collisionNormal = (colliderB.owner.position.Substract(colliderA.owner.position)).Normalize();

            ApplyCollisionImpulse(colliderA, colliderB, velocityA, velocityB, relativeVelocity, collisionNormal, deltaTime);

            ApplyAngularImpulse(rigidbodyA, rigidbodyB, relativeVelocity, collisionNormal, deltaTime);

            colliderA.owner.contactNormal = collisionNormal.MultiplyByScalar(-1);
            colliderB.owner.contactNormal = collisionNormal;
        }

        SolveConstraints(deltaTime);
    }

    void SolveConstraints(float deltaTime)
    {
        for(int i = 0; i < constraints.size(); i++)
        {
            Constraint constraint = constraints.get(i);
            if (constraint == null) continue;
            if (!constraint.IsValid()) continue;

            float stretchAmount = constraint.GetStretchAmount();

            switch (constraint.constraintType)
            {
                case ROD:
                    if (abs(stretchAmount - constraint.length) > 0){
                        Vector3D collisionNormal = constraint.GetCollisionNormal();

                        CorrectConstraintPosition(constraint.collider1, constraint.collider2, collisionNormal, constraint.length);
                    }

                    break;
                case CABLE:
                    if (stretchAmount - constraint.length > 0){
                        Vector3D collisionNormal = constraint.GetCollisionNormal();

                        CorrectConstraintPosition(constraint.collider1, constraint.collider2, collisionNormal, constraint.length);
                        
                        Vector3D velocity1 = constraint.collider1.owner.GetLinearVelocity();
                        Vector3D velocity2 = constraint.collider2.owner.GetLinearVelocity();
                        Vector3D relativeVelocity = velocity1.Substract(velocity2);

                        ApplyCollisionImpulse(constraint.collider1, constraint.collider2, constraint.collider1.owner.GetLinearVelocity(), constraint.collider2.owner.GetLinearVelocity(), relativeVelocity, collisionNormal, deltaTime);
                    }
                    break;
                default:
                    break;
            }
        }
    }


    boolean IsColliding(SphereCollider collA, SphereCollider collB){

        float distance = collA.owner.position.Distance(collB.owner.position);

        if (collA.owner.InverseMass() == 0 && collB.owner.InverseMass() == 0)
            return false;
            
        if(distance > (collA.owner.radius + collB.owner.radius))
            return false;

        return true;
    }

    void CorrectCollidingPosition(SphereCollider collA, SphereCollider collB, Vector3D collisionNormal){

        float distance = collA.owner.position.Distance(collB.owner.position);

        float d = distance - (collA.owner.radius + collB.owner.radius);

        //Test avec invert mass
        float invA = collA.owner.InverseMass();
        float invB = collB.owner.InverseMass();
        float totalInv = invA + invB;

        if (totalInv == 0)
            return;

        collA.owner.AddPosition(collisionNormal.MultiplyByScalar(-d * invA / totalInv));
        collB.owner.AddPosition(collisionNormal.MultiplyByScalar(d * invB / totalInv));
    }

    void CorrectConstraintPosition(SphereCollider collA, SphereCollider collB, Vector3D collisionNormal, float constraintLength){
        float distance = collA.owner.position.Distance(collB.owner.position);

        float d = (distance - constraintLength);

        //Pareil, test avec invert mass
        float invA = collA.owner.InverseMass();
        float invB = collB.owner.InverseMass();
        float totalInv = invA + invB;
        if (totalInv == 0) return;

        collA.owner.AddPosition(collisionNormal.MultiplyByScalar(d * invA / totalInv));
        collB.owner.AddPosition(collisionNormal.MultiplyByScalar(-d * invB / totalInv));
    }

    void ApplyCollisionImpulse(SphereCollider collA, SphereCollider collB, Vector3D velocityA, Vector3D velocityB, Vector3D relativeVelocity, Vector3D collisionNormal, float deltaTime){

        float velAlongNormal = relativeVelocity.ScalarProduct(collisionNormal);

        if (velAlongNormal <= 0)
            return;

        float massA = collA.owner.GetMass();
        float massB = collB.owner.GetMass();

        if (massA == 0 && massB == 0)
            return;

        float magnitude = ComputeMagnitudeImpulsion(collA.owner.InverseMass(), collB.owner.InverseMass(), relativeVelocity, collisionNormal, coefRestitution);
        
        if (magnitude == 0)
            return;

        Vector3D impulsion = collisionNormal.MultiplyByScalar(magnitude);
        Vector3D impulsionA = impulsion.MultiplyByScalar(collA.owner.InverseMass());
        Vector3D impulsionB = impulsion.MultiplyByScalar(collB.owner.InverseMass());

        Vector3D newVelocityA = velocityA.Substract(impulsionA);
        Vector3D newVelocityB = velocityB.Add(impulsionB);

        //Check Object Stationary
        Vector3D gravityDeltaTime = gravity.MultiplyByScalar(deltaTime);

        collA.owner.isResting = false;
        collB.owner.isResting = false;

        if (gravityDeltaTime.Norm() > velocityA.Norm()){
            //Object A is stationary, apply impulse to B
            collA.owner.isResting = true;
            collB.owner.linearVelocity = newVelocityB;
            return;
        }
        if (gravityDeltaTime.Norm() > velocityB.Norm()){
            //Object B is stationary, apply impulse to A
            collB.owner.isResting = true;
            collA.owner.linearVelocity = newVelocityA;
            return;
        }

        if (collA.owner.mass != INFINITE_MASS){
            collA.owner.linearVelocity = newVelocityA;
        }

        if (collB.owner.mass != INFINITE_MASS){
            collB.owner.linearVelocity = newVelocityB;
        }
    }

    void ApplyAngularImpulse(RigidBody rigidbodyA, RigidBody rigidbodyB, Vector3D relativeVelocity, Vector3D collisionNormal, float deltaTime){
        float magnitude = ComputeMagnitudeImpulsion(rigidbodyA.InverseMass(), rigidbodyB.InverseMass(), relativeVelocity, collisionNormal, coefRestitution);
        Vector3D impulsion = collisionNormal.MultiplyByScalar(magnitude);

        Vector3D deltaPA = impulsion;
        Vector3D deltaPB = impulsion.MultiplyByScalar(-1);

        float sumRadius = rigidbodyA.radius + rigidbodyB.radius;

        if (sumRadius == 0f)
            return;

        Vector3D contactPoint = (rigidbodyA.position.MultiplyByScalar(rigidbodyA.radius).Add(rigidbodyB.position.MultiplyByScalar(rigidbodyB.radius))).MultiplyByScalar(1/(sumRadius));

        Vector3D rA = contactPoint.Substract(rigidbodyA.position);
        Vector3D rB = contactPoint.Substract(rigidbodyB.position);

        rA = rA.Normalize();
        rB = rB.Normalize();

        Vector3D deltaLA = rA.Multiply(deltaPA);
        Vector3D deltaLB = rB.Multiply(deltaPB);

        Vector3D deltaWA = Vector3D.MultiplyByMatrix(Matrix3x3.Invert(rigidbodyA.ComputeInertiaTensor()), deltaLA);
        Vector3D deltaWB = Vector3D.MultiplyByMatrix(Matrix3x3.Invert(rigidbodyB.ComputeInertiaTensor()), deltaLB);

        if (rigidbodyA.mass != INFINITE_MASS){
            rigidbodyA.angularVelocity = rigidbodyA.angularVelocity.Add(deltaWA);
        }

        if (rigidbodyB.mass != INFINITE_MASS){
            rigidbodyB.angularVelocity = rigidbodyB.angularVelocity.Add(deltaWB);
        }
    }

    float ComputeMagnitudeImpulsion(float InverseMassA, float InverseMassB, Vector3D relativeVelocity, Vector3D collisionNormal, float coefRestitution){

        float magnitudeNumerator = relativeVelocity.ScalarProduct(collisionNormal);
        magnitudeNumerator = magnitudeNumerator * (coefRestitution + 1f);

        float magnitudeDenominator = (collisionNormal.ScalarProduct(collisionNormal)) * (InverseMassA + InverseMassB);

        if (magnitudeDenominator == 0)
            return 0;

        float magnitude = magnitudeNumerator / magnitudeDenominator;

        return magnitude;
    }

    boolean IsColliding(RigidBody rbA, RigidBody rbB){
        ArrayList<Vector3D> separationAxis = ComputeTestedAxis(rbA, rbB);
        for (int i = 0; i < separationAxis.size(); ++i)
        {
            Vector3D MinMaxA = rbA.ProjectRigidBodyOnAxis(separationAxis.get(i));
            Vector3D MinMaxB = rbB.ProjectRigidBodyOnAxis(separationAxis.get(i));
            if ((MinMaxA.x > MinMaxB.x && MinMaxA.x < MinMaxB.y) || (MinMaxA.y > MinMaxB.x && MinMaxA.y < MinMaxB.y))
            {
                continue;
            }
            if ((MinMaxB.x > MinMaxA.x && MinMaxB.x < MinMaxA.y) || (MinMaxB.y > MinMaxA.x && MinMaxB.y < MinMaxA.y))
            {
                continue;
            }
            return false;
        }
        
        return true;
    }

    ArrayList<Vector3D> ComputeTestedAxis(RigidBody rbA, RigidBody rbB){
        ArrayList<Vector3D> testedAxis = new ArrayList<Vector3D>();

        ArrayList<Vector3D> normalsFaces = rbA.GetAxisToFacesNormal();
        for (int i = 0; i < normalsFaces.size(); ++i){
            testedAxis.add(normalsFaces.get(i));
        }
        
        normalsFaces = rbB.GetAxisToFacesNormal();
        for (int i = 0; i < normalsFaces.size(); ++i){
            testedAxis.add(normalsFaces.get(i));
        }

        ArrayList<Vector3D> edgesA = rbA.GetEdges();
        ArrayList<Vector3D> edgesB = rbB.GetEdges();

        for (int i = 0; i < edgesA.size(); ++i){
            for (int j = 0; j < edgesB.size(); ++j){
                testedAxis.add(edgesA.get(i).Multiply(edgesB.get(i)));
            }
        }

        return testedAxis;
    }
}