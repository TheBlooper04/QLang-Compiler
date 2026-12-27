>> Valid program: it uses most constructions of Q-Lang

define label done;

>> Declarations
counter : global integer = 0;
a, b : float;
matrix : integer table[3] table[2] = [[1, 2, 3], [4, 5, 6]];
point : integer tuple = (1, 2);
single : integer tuple = (5,);
buffer : integer constant pointer = allocate integer[10 * 2];

declare global (
    name : string = "Q-Lang";
    initial : character = 'Q';
);
declare constant integer ( MIN = 0; MAX = $FF; );

>> Function with parameters, loops and conversions
define function average(values : integer table[5], size : constant integer): float
    sum : integer = 0;
    for i in integer range [0 .. size) loop
        sum += values[i];
    end loop;
    return sum as float / size;
end function;

define procedure reset(p : integer pointer):
    ~p = 0;
    return early;
end procedure;

define procedure nothing():
    pass;
end procedure;

define procedure main():
    values : integer table[5] = [1, 2, 3, 4, 5];
    result : float = call average with args(values, 5);
    x, y : integer;

    >> Precedence and associativity
    x = 1 + 2 * 3 - -4;
    x = y = (1 + 2) * 3;
    y = x > 0 ? x : -x;
    y mod= 2;

    >> Conditionals
    if not x == 1 and y < 10 or False then
        x++;
    elseif x == 2 then
        --y;
    elseif x == 3 then
        pass;
    else
        if matrix[1][0] != 4 then
            goto done;
        end if;
    end if;

    >> Loops
    while True loop
        counter++;
        if counter >= 100 then
            break;
        end if;
    end loop;
    for i in long range [0 .. 10] loop
        call nothing;
    end loop;

    >> Labels and memory
    define label cleanup:
    call reset with args(@x);
    deallocate buffer;

    done:
    return early;
end procedure;
