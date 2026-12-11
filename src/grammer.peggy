{{
    function convertInt(str) {
        return parseInt(str);
    }
}}

// Program
program = ws expr:(integer / identifier) ws {
    return ({
        type: "Program",
        body: [{
            type: "ExpressionStatement",
            expression: expr
        }]
    });
}
// Literal
// 識別子（参考：https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Lexical_grammar#identifiers)
identifier = str:$([$_\p{ID_Start}][$\p{ID_Continue}]*) {
    return ({
        type: "Identifier",
        name: str
    });
}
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