using UnityEngine;
#if UNITY_EDITOR
using UnityEditor;
#endif

[DisallowMultipleComponent]
public sealed class SmallHoursGridSnap3D : MonoBehaviour
{
    public static Vector3 Snap(Vector3 pos)
    {
        return new Vector3(
            Mathf.Round(pos.x / 2f) * 2f,
            0f,
            Mathf.Round(pos.z / 2f) * 2f);
    }

    public static Quaternion Facing(int step)
    {
        return Quaternion.Euler(0f, (step % 4) * 90f, 0f);
    }

    // Call from a placement tool or a runtime raycast against the ground.
    public void Place(Vector3 hitPoint, int step)
    {
#if UNITY_EDITOR
        if (!Application.isPlaying)
            Undo.RecordObject(transform, "Place grid module");
#endif
        transform.SetPositionAndRotation(Snap(hitPoint), Facing(step));
#if UNITY_EDITOR
        if (!Application.isPlaying && PrefabUtility.IsPartOfPrefabInstance(transform))
            PrefabUtility.RecordPrefabInstancePropertyModifications(transform);
#endif
    }

    [ContextMenu("Snap to 2 m grid")]
    public void SnapNow()
    {
        Place(transform.position, Mathf.RoundToInt(transform.eulerAngles.y / 90f));
    }

    [ContextMenu("Turn 90 degrees on grid")]
    public void Turn()
    {
        Place(transform.position, Mathf.RoundToInt(transform.eulerAngles.y / 90f) + 1);
    }
}
