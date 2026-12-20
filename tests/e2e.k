import std;
import schema_evol from "..";

fn main() {
    var v1 = schema_evol::SchemaDef { .. };
    assert(schema_evol::add_field(v1, "id", "i32", true, false));
    var v2 = schema_evol::SchemaDef { .. };
    assert(schema_evol::add_field(v2, "id", "i64", true, false)); // widening ok
    assert(schema_evol::add_field(v2, "tag", "str", false, false)); // optional addition ok

    var rep = schema_evol::EvolReport { .. };
    assert(schema_evol::compare_schema(v1, v2, rep) == 0 && rep.compatible && rep.breaking_count == 0);

    // Adding required field without default breaks compatibility
    var v3 = v2;
    assert(schema_evol::add_field(v3, "tenant", "str", true, false));
    let rc_b = schema_evol::compare_schema(v1, v3, rep);
    assert(rc_b == 3 && !rep.compatible && schema_evol::evol_diagnostic(rc_b) == "breaking_new_required_field");
    print("E2E OK");
}
