using UnityEngine;

public class HighwayGameBootstrap : MonoBehaviour
{
    public int roadSegments = 7;
    public float segmentLength = 80f;
    public float roadWidth = 12f;
    public float buildingSpacing = 22f;

    void Start()
    {
        Application.targetFrameRate = 60;
        RenderSettings.ambientLight = new Color(.62f, .64f, .68f);
        var sun = new GameObject("Sun").AddComponent<Light>();
        sun.type = LightType.Directional;
        sun.intensity = 1.15f;
        sun.transform.rotation = Quaternion.Euler(42f, -28f, 0f);

        for (int i = 0; i < roadSegments; i++)
        {
            float z = i * segmentLength;
            Cube("Road", new Vector3(0,-.12f,z+segmentLength*.5f), new Vector3(roadWidth,.24f,segmentLength), new Color(.12f,.13f,.15f));
            Cube("Left shoulder", new Vector3(-7,-.08f,z+segmentLength*.5f), new Vector3(1.4f,.16f,segmentLength), new Color(.35f,.34f,.31f));
            Cube("Right shoulder", new Vector3(7,-.08f,z+segmentLength*.5f), new Vector3(1.4f,.16f,segmentLength), new Color(.35f,.34f,.31f));
            for (float m=5; m<segmentLength; m+=12)
                Cube("Lane dash", new Vector3(0,.015f,z+m), new Vector3(.16f,.035f,5.5f), new Color(.9f,.88f,.8f));
        }

        var car = new GameObject("Player Sports Car");
        car.transform.position = new Vector3(0,.1f,8);
        Cube("Car body", car.transform.position+new Vector3(0,.55f,0), new Vector3(2.1f,.62f,4.3f), new Color(.72f,.035f,.045f), car.transform);
        Cube("Car cabin", car.transform.position+new Vector3(0,1.05f,-.25f), new Vector3(1.55f,.62f,2.05f), new Color(.055f,.075f,.095f), car.transform);
        for(int s=-1;s<=1;s+=2) for(int a=-1;a<=1;a+=2)
        {
            var w=GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            w.name="Tyre"; w.transform.SetParent(car.transform,false);
            w.transform.localPosition=new Vector3(s*1.03f,.34f,a*1.35f);
            w.transform.localRotation=Quaternion.Euler(0,0,90);
            w.transform.localScale=new Vector3(.62f,.19f,.62f);
            w.GetComponent<Renderer>().material.color=new Color(.025f,.025f,.03f);
        }
        car.AddComponent<PlayerCarController>();
        var cameraObject = new GameObject("Chase Camera");
        cameraObject.AddComponent<Camera>();
        cameraObject.AddComponent<AudioListener>();
        var cam = cameraObject.AddComponent<ChaseCamera>();
        cam.target=car.transform;

        for(int side=-1;side<=1;side+=2)
        for(int i=0;i<roadSegments*4;i++)
        {
            float z=12+i*buildingSpacing, h=Random.Range(5f,15f), width=Random.Range(7f,12f), depth=Random.Range(8f,14f);
            float x=side*Random.Range(13f,19f);
            Cube("Roadside house",new Vector3(x,h*.5f-.1f,z),new Vector3(width,h,depth),new Color(Random.Range(.42f,.72f),Random.Range(.38f,.62f),Random.Range(.3f,.52f)));
            Cube("Roof",new Vector3(x,h+.04f,z),new Vector3(width+.2f,.18f,depth+.2f),new Color(.25f,.25f,.24f));
        }
    }

    GameObject Cube(string n, Vector3 p, Vector3 s, Color c, Transform parent=null)
    {
        var o=GameObject.CreatePrimitive(PrimitiveType.Cube);
        o.name=n; o.transform.position=p; o.transform.localScale=s;
        if(parent) o.transform.SetParent(parent,true);
        o.GetComponent<Renderer>().material.color=c;
        return o;
    }
}