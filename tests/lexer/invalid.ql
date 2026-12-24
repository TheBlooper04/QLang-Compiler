>> Each statement below contains exactly one lexical error.

define function main() : integer
    >> Numbers
    a : integer = 007;
    b : integer = %102;
    c : integer = #789;
    d : integer = $ff;
    e : double = 007.5;
    f : double = 1.5E;

    >> Identifiers
    7days : integer = 7;

    >> Character literals
    g : character = '';
    h : character = 'ab';
    i : character = '\q';
    j : character = 'a;

    >> String literals
    k : string = "bad \q escape";
    l : string = "never closed;

    >> Unknown symbols
    m : boolean = a & b;
    n : boolean = !m;

    return 0;
end function;