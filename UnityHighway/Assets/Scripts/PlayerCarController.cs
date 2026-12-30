using UnityEngine;

public class PlayerCarController : MonoBehaviour
{
    public float forwardSpeed = 22f;
    public float steeringSpeed = 9f;
    public float roadLimit = 4.6f;
    float touchStartX;

    void Update()
    {
        float steer = Input.GetAxisRaw("Horizontal");
        if (Input.touchCount > 0)
        {
            Touch t = Input.GetTouch(0);
            if (t.phase == TouchPhase.Began) touchStartX = t.position.x;
            if (t.phase == TouchPhase.Moved)
                steer = Mathf.Clamp((t.position.x-touchStartX)/(Screen.width*.22f),-1f,1f);
        }
        transform.position += Vector3.forward*(forwardSpeed*Time.deltaTime);
        Vector3 p=transform.position;
        p.x=Mathf.Clamp(p.x+steer*steeringSpeed*Time.deltaTime,-roadLimit,roadLimit);
        transform.position=p;
        Vector3 e=transform.eulerAngles;
        e.y=Mathf.LerpAngle(e.y,steer*8f,Time.deltaTime*5f);
        transform.eulerAngles=e;
    }
}