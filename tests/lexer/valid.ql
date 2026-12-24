>> Every token in this file is valid: no errors expected.

define function sum_up_to(n : constant integer) : integer
    total : integer = 0;
    i : integer = 1;

    while i <= n loop
        total += i;
        i += 1;
    end loop;

    return total;
end function;

define procedure literals():
    >> Integers in every base
    a : integer = 0;
    b : integer = %0101;
    c : integer = #755;
    d : integer = $FF8800;

    >> Real numbers
    e : double = 3.05;
    f : double = 1.5E+05;
    g : double = 2.0e-3;

    >> Characters and strings, with escapes
    h : character = 'A';
    i : character = '\n';
    j : character = '\'';
    k : string = "";
    l : string = "a \"quoted\" word \\ done";
    m : string = ">> not a comment";

    >> Sequences that are easy to split wrongly
    for x in integer range[0..10) loop
        a = a--b;
        a mod= 7;
        a //= 2;
        while_count : integer = a // b;
    end loop;
end procedure;

define function main() : integer
    limit : integer = 10;
    result : integer = call sum_up_to with args(limit);

    return (result == 55) ? 0 : 1;
end function;