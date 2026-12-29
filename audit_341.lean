-- Axiom audit for the erdos-341-replay build (run with LEAN_PATH; NEVER
-- `lake env lean` on hardlinked-package projects).
import Erdos341Bridge

#print axioms Erdos341Bridge.fc_erdos_341
#print axioms Erdos341.not_erdos_341
#print axioms Erdos341.erdos_341_negative
