{{
    function convertInt(str) {
        return parseInt(str);
    }
}}

// Program
program = proc:(procedures+) {
    console.log("program root");
}
// procedures
procedures = subProcedure;
subProcedure = _* "Sub" _+ identifier _* "(" _* ")" _* br stmt:statements* _* "End" _+ "Sub" _* br? {
    console.log("suv procedure");
}
// statements
statements = _* integer _* br / _* br;
// Literal
// 識別子（参考：https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Lexical_grammar#identifiers)
identifier = str:$([$_\p{ID_Start}][$\p{ID_Continue}]*) {
    console.log(`identifier: ${str}`);
}
integer = val:$[0-9]+ {
    const value = convertInt(val);
    console.log(`integer: ${value}`);
}
// 空白・改行
ws = (_ / br)*;
_ = [ \t]+;
br = [\r\n]+;