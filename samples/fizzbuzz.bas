Attribute VB_Name = "Module2"
Sub WhileFizzBuzz()
    Dim i As Integer
    Const n As Integer = 30
    i = 1
    Do While i <= n
        If i Mod 15 = 0 Then
            Debug.Print "FizzBuzz"
        ElseIf i Mod 3 = 0 Then
            Debug.Print "Fizz"
        ElseIf i Mod 5 = 0 Then
            Debug.Print "Buzz"
        Else
            Debug.Print i
        End If
        i = i + 1
    Loop
End Sub

Sub ForFizzBuzz()
    Dim i As Integer
    Const n As Integer = 30
    For i = 1 To n Step 1
        If i Mod 15 = 0 Then
            Debug.Print "FizzBuzz"
        ElseIf i Mod 3 = 0 Then
            Debug.Print "Fizz"
        ElseIf i Mod 5 = 0 Then
            Debug.Print "Buzz"
        Else
            Debug.Print i
        End If
    Next i
End Sub
