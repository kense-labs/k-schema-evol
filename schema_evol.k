namespace schema_evol;

import std;
import .internal.schema_evol_core;

struct FieldDef {
    name:        u8[..23] = "",
    ftype:       u8[..15] = "",
    required:    bool     = false,
    has_default: bool     = false,
}

struct SchemaDef {
    fields: FieldDef[8] = [FieldDef { .. }; 8],
    count:  i64         = 0,
}

struct EvolReport {
    compatible:     bool = false,
    breaking_count: i64  = 0,
    first_reason:   i64  = 0, // 0=ok 1=field_removed 2=type_incompatible 3=new_required_without_default
}

inline fn evol_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "backward_compatible"; }
    if rc == 1 { return "breaking_field_removed"; }
    if rc == 2 { return "breaking_type_changed"; }
    return "breaking_new_required_field";
}

inline fn add_field(s: SchemaDef&, name: const u8[:], ftype: const u8[:], required: bool, has_default: bool) -> bool {
    if s.count >= 8 || name.len > 23 || ftype.len > 15 { return false; }
    s.fields[(s.count) & 7] = FieldDef { name: name, ftype: ftype, required: required, has_default: has_default };
    s.count += 1;
    return true;
}

inline fn find_field(s: SchemaDef&, name: const u8[:]) -> i64 {
    for i in s.count {
        if s.fields[(i) & 7].name[..] == name { return i; }
    }
    return -1;
}

inline fn compare_schema(old_s: SchemaDef&, new_s: SchemaDef&, rep: EvolReport&) -> i64 {
    rep = EvolReport { .. };
    var breaks: i64 = 0;
    var reason: i64 = 0;
    // Every old field must exist in new schema with compatible type
    for i in old_s.count {
        let old_f = old_s.fields[(i) & 7];
        let j = find_field(new_s, old_f.name[..]);
        if j < 0 {
            breaks += 1;
            if reason == 0 { reason = 1; }
        } else if !schema_evol_core::types_compatible(old_f.ftype[..], new_s.fields[(j) & 7].ftype[..]) {
            breaks += 1;
            if reason == 0 { reason = 2; }
        }
    }
    // Newly added fields cannot be required without a default
    for j in new_s.count {
        let new_f = new_s.fields[(j) & 7];
        if find_field(old_s, new_f.name[..]) < 0 {
            if new_f.required && !new_f.has_default {
                breaks += 1;
                if reason == 0 { reason = 3; }
            }
        }
    }
    rep = EvolReport { compatible: breaks == 0, breaking_count: breaks, first_reason: reason };
    return reason;
}
