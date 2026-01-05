import Lake
open Lake DSL

package «pizza-proof» where
  -- aggiungi qui le opzioni di configurazione del pacchetto 🍕

lean_lib «PizzaProof» where
  -- aggiungi qui le opzioni di configurazione della libreria 🤌

@[default_target]
lean_exe «pizza-proof» where
  root := `Main
