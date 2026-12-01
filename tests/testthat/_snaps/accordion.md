# accordion() validates heading_level

    Code
      accordion(panel, heading_level = 0)
    Condition
      Error in `accordion()`:
      ! `heading_level` must be a whole number from 1 to 6.

---

    Code
      accordion(panel, heading_level = 2.5)
    Condition
      Error in `accordion()`:
      ! `heading_level` must be a whole number from 1 to 6.

---

    Code
      accordion(panel, heading_level = "2")
    Condition
      Error in `accordion()`:
      ! `heading_level` must be a whole number from 1 to 6.

---

    Code
      accordion(panel, heading_level = 7)
    Condition
      Error in `accordion()`:
      ! `heading_level` must be a whole number from 1 to 6.

# accordion_panel_insert() validates heading_level

    Code
      insert(heading_level = 0)
    Condition
      Error in `accordion_panel_insert()`:
      ! `heading_level` must be a whole number from 1 to 6.

