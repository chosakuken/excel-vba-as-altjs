Attribute VB_Name = "Module3"
Sub IsPrime()
    Dim i As Integer, result As Boolean
    Const n As Integer = 57
    result = True
    For i = 2 To n
        If n Mod i = 0 Then
            result = False
        End If
    Next
    Debug.Print "result:" & result
End Sub
