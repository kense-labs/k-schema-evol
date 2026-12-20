import std;
import schema_evol from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for keep_old in 2 {
        for type_mode in 3 {
            for add_req in 2 {
                for add_def in 2 {
                    var old_s = schema_evol::SchemaDef { .. };
                    assert(schema_evol::add_field(old_s, "a", "i32", true, false));
                    var new_s = schema_evol::SchemaDef { .. };
                    if keep_old == 1 {
                        let nt = if type_mode == 0 { "i32" } else if type_mode == 1 { "i64" } else { "str" };
                        assert(schema_evol::add_field(new_s, "a", nt, true, false));
                    }
                    assert(schema_evol::add_field(new_s, "b", "str", add_req == 1, add_def == 1));
                    let expected = keep_old == 1 && type_mode <= 1 && (add_req == 0 || add_def == 1);
                    var rep = schema_evol::EvolReport { .. };
                    let rc = schema_evol::compare_schema(old_s, new_s, rep);
                    let actual = rc == 0;
                    let post = if expected { rep.compatible && rep.breaking_count == 0 } else { !rep.compatible && rep.breaking_count >= 1 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
