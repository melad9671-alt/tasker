using UnityEngine;

public class ChaseCamera : MonoBehaviour
{
    public Transform target;
    public Vector3 offset = new Vector3(0f,5.2f,-9.5f);
    public float followSmooth = 7f;

    void LateUpdate()
    {
        if(!target) return;
        Vector3 desired=target.position+target.TransformDirection(offset);
        transform.position=Vector3.Lerp(transform.position,desired,Time.deltaTime*followSmooth);
        transform.LookAt(target.position+Vector3.up*1.1f+Vector3.forward*5f);
    }
}