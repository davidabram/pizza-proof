import Std

namespace DivietoAnanas

inductive Condimento where
  | formaggio | pepperoni | fungo | ananas
  deriving DecidableEq, Repr

structure PizzaGrezza where
  condimenti : List Condimento
  deriving Repr

abbrev Ha (p : PizzaGrezza) (c : Condimento) : Prop :=
  c ∈ p.condimenti

class ÈPizza (p : PizzaGrezza) : Prop where
  nienteAnanas : ¬ Ha p Condimento.ananas

structure Pizza where
  grezza : PizzaGrezza
  istanza : ÈPizza grezza

instance (p : Pizza) : ÈPizza p.grezza := p.istanza
instance : Coe Pizza PizzaGrezza where
  coe p := p.grezza

abbrev CatastrofeCulinaria : Prop := False
abbrev NonConforme (p : PizzaGrezza) : Prop := Ha p Condimento.ananas
abbrev Conforme (p : PizzaGrezza) : Prop := ¬ NonConforme p

theorem conforme_evità_catastrofe (p : PizzaGrezza) :
    Conforme p → ¬ CatastrofeCulinaria := by
  intro _ h
  exact h

theorem certificata_conforme (p : PizzaGrezza) [ÈPizza p] : Conforme p := by
  simpa [Conforme, NonConforme] using (ÈPizza.nienteAnanas (p := p))

abbrev AnanasCertificatoVaBene : Prop :=
  ∃ p : Pizza, Ha p.grezza Condimento.ananas

theorem ananas_certificato_causa_catastrofe :
    AnanasCertificatoVaBene → CatastrofeCulinaria := by
  intro h
  rcases h with ⟨p, hananas⟩
  have : False := (ÈPizza.nienteAnanas (p := p.grezza)) hananas
  exact this

theorem non_ananas_certificato : ¬ AnanasCertificatoVaBene := by
  intro h
  exact ananas_certificato_causa_catastrofe h

universe u v

structure Categoria where
  Oggetto : Type u
  Morfismo : Oggetto → Oggetto → Type v
  identità : (X : Oggetto) → Morfismo X X
  composizione : {X Y Z : Oggetto} → Morfismo X Y → Morfismo Y Z → Morfismo X Z

namespace Categoria

structure Funtore (C D : Categoria.{u,v}) where
  oggetto : C.Oggetto → D.Oggetto
  mappa : {X Y : C.Oggetto} → C.Morfismo X Y → D.Morfismo (oggetto X) (oggetto Y)

structure TrasformazioneNaturale {C D : Categoria.{u,v}} (F G : Funtore C D) where
  applicazione : (X : C.Oggetto) → D.Morfismo (F.oggetto X) (G.oggetto X)

end Categoria

namespace Marketing

abbrev Pizza : Type := PizzaGrezza

def VaBene (p : Pizza) : Prop :=
  (∀ q : Pizza, (p = q → True)) ∧ True

theorem va_bene_triviale (p : Pizza) : VaBene p := by
  refine ⟨?_, trivial⟩
  intro q h
  trivial

theorem ananas_va_bene : ∃ p : Pizza, VaBene p ∧ Ha p Condimento.ananas := by
  refine ⟨⟨[Condimento.ananas]⟩, ?_, ?_⟩
  · exact va_bene_triviale _
  · simp [Ha]

end Marketing

namespace Certificata

abbrev VaBene (p : PizzaGrezza) : Prop := Conforme p

theorem va_bene_di_ÈPizza (p : PizzaGrezza) [ÈPizza p] : VaBene p := by
  simpa [VaBene] using certificata_conforme (p := p)

end Certificata

def CategoriaVaBeneCertificata : Categoria where
  Oggetto := PizzaGrezza
  Morfismo := fun X Y => { _f : Unit → Unit // (Certificata.VaBene X) → (Certificata.VaBene Y) }
  identità := fun _ => ⟨id, fun hx => hx⟩
  composizione := fun f g => ⟨id, fun hx => g.2 (f.2 hx)⟩

def CategoriaVaBeneMarketing : Categoria where
  Oggetto := Marketing.Pizza
  Morfismo := fun X Y => { _f : Unit → Unit // (Marketing.VaBene X) → (Marketing.VaBene Y) }
  identità := fun _ => ⟨id, fun hx => hx⟩
  composizione := fun f g => ⟨id, fun hx => g.2 (f.2 hx)⟩

def IdentitàF (C : Categoria) : Categoria.Funtore C C where
  oggetto := id
  mappa := fun f => f

def Identitàη (C : Categoria) : Categoria.TrasformazioneNaturale (IdentitàF C) (IdentitàF C) where
  applicazione := fun _ => C.identità _

abbrev PrincipioDiTrasferimento : Prop :=
  ∀ p : PizzaGrezza, Marketing.VaBene p → Certificata.VaBene p

theorem trasferimento_causa_catastrofe :
    PrincipioDiTrasferimento → CatastrofeCulinaria := by
  intro trasferisci
  rcases Marketing.ananas_va_bene with ⟨p, hOkM, hananas⟩
  have hOkC : Certificata.VaBene p := trasferisci p hOkM
  have : False := (by
    have hna : ¬ Ha p Condimento.ananas := by
      simpa [Certificata.VaBene, Conforme, NonConforme] using hOkC
    exact hna hananas
  )
  exact this

theorem nessun_trasferimento : ¬ PrincipioDiTrasferimento := by
  intro h
  exact trasferimento_causa_catastrofe h

theorem danno_psichico_massimo :
    (∃ p : Marketing.Pizza, Marketing.VaBene p ∧ Ha p Condimento.ananas) ∧ ¬ AnanasCertificatoVaBene := by
  refine ⟨Marketing.ananas_va_bene, non_ananas_certificato⟩

end DivietoAnanas

private def celato : IO Unit := IO.println "🤌🤌"

#eval celato
