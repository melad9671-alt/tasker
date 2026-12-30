using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class BuildSetup
{
    public static void BuildAndroid()
    {
        Directory.CreateDirectory("Assets/Scenes");
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        var bootstrap = new GameObject("Game Bootstrap");
        bootstrap.AddComponent<HighwayGameBootstrap>();
        EditorSceneManager.SaveScene(scene, "Assets/Scenes/Highway.unity");
        PlayerSettings.productName = "Endless Highway 3D";
        PlayerSettings.companyName = "Indie Studio";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.indie.endlesshighway3d");
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
        PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel23;
        EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene("Assets/Scenes/Highway.unity", true) };
        var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions {
            scenes = new[] { "Assets/Scenes/Highway.unity" },
            locationPathName = "Build/EndlessHighway.apk",
            target = BuildTarget.Android,
            options = BuildOptions.None
        });
        if (report.summary.result != UnityEditor.Build.Reporting.BuildResult.Succeeded)
            throw new System.Exception("Android build failed: " + report.summary.result);
    }
}
