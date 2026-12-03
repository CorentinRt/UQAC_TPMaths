class AABB
{
    Vector3D p;                       // centre
    float[] d = new float[3];         // demi longueur

    AABB(Vector3D center, float dx, float dy, float dz)
    {
        p = center;
        d[0] = dx;
        d[1] = dy;
        d[2] = dz;
    }

    float Center(int i)
    {
        if (i == 0) return p.x;
        if (i == 1) return p.y;
        return p.z;
    }

    boolean Intersect(AABB other)
    {
        for (int i = 0; i < 3; i++)
        {
            if (abs(Center(i) - other.Center(i)) > d[i] + other.d[i])
                return false;
        }
        return true;
    }

    // debug
    void Draw(color c)
    {
        pushMatrix();
        noFill();
        stroke(c);
        translate(p.x * pixelsPerMeter, p.y * pixelsPerMeter, p.z * pixelsPerMeter);
        box(2 * d[0] * pixelsPerMeter, 2 * d[1] * pixelsPerMeter, 2 * d[2] * pixelsPerMeter);
        popMatrix();
    }
}

// AABB monde d'un rb -> OBB en fait
AABB ComputeAABB(RigidBody rb)
{
    Matrix3x3 R = rb.ComputeRotationMatrix(rb.rotation);

    // centre de la boite
    Vector3D center = rb.position.Substract(Vector3D.MultiplyByMatrix(R, rb.massOffset));

    // axe local monde
    Vector3D ax = Vector3D.MultiplyByMatrix(R, new Vector3D(1, 0, 0));
    Vector3D ay = Vector3D.MultiplyByMatrix(R, new Vector3D(0, 1, 0));
    Vector3D az = Vector3D.MultiplyByMatrix(R, new Vector3D(0, 0, 1));

    float hx = rb.width / 2;
    float hy = rb.height / 2;
    float hz = rb.depth / 2;

    // e pour etendue
    float ex = abs(ax.x) * hx + abs(ay.x) * hy + abs(az.x) * hz;
    float ey = abs(ax.y) * hx + abs(ay.y) * hy + abs(az.y) * hz;
    float ez = abs(ax.z) * hx + abs(ay.z) * hy + abs(az.z) * hz;

    return new AABB(center, ex, ey, ez);
}
