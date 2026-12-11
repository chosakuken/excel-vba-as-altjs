{{
    function convertInt(str) {
        return parseInt(str);
    }
}}

// Program
program = ws int:integer ws {
    return ({
        type: "Program",
        body: [{
            type: "ExpressionStatement",
            expression: int
        }]
    });
}
// Literal
integer = value:$[0-9]+ {
    return ({
        type: "Literal",
        value: convertInt(value)
    });
}
// 空白・改行
ws = (_ / br)*;
_ = [ \t]+;
br = [\r\n]+;