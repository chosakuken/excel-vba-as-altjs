{{
    function convertInt(str) {
        return parseInt(str);
    }
}}
program = ws int:Integer ws {
    return {
        type: "Program",
        body: {
            type: "ExpressionStatement",
            expression: int
        }
    }
}
// Literal
Integer = value:$[0-9]+{
    return {
        type: "Literal",
        value: convertInt(value)
    }
}
// 空白・改行
ws = (_ / br)*
_ = [ \t]+;
br = [\r\n]+;