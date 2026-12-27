"
I damage expressions and models at random, as a broken file, a careless edit or a hostile author would. They must give a clear error or an answer, and nothing else.

	(DMNDamager seed: 1) nextExpression.
	(DMNDamager seed: 1) nextModel

Instance Variables
	random: a Random. The same seed gives the same texts
	maker: a FEELExpressionMaker, for the expressions to damage
	models: the texts of the models of the official kit
"
Class {
	#name : 'DMNDamager',
	#superclass : 'Object',
	#instVars : [
		'random',
		'maker',
		'models'
	],
	#category : 'DMN-Tests-Damage',
	#package : 'DMN-Tests',
	#tag : 'Damage'
}

{ #category : 'instance creation' }
DMNDamager class >> seed: anInteger [

	^ self new
		  setSeed: anInteger;
		  yourself
]

{ #category : 'damaging' }
DMNDamager >> damageDocument: aDocument [

	| elements element target choice |
	elements := aDocument allElements reject: [ :each | each == aDocument root ].
	elements ifEmpty: [ ^ self ].
	element := self oneOf: elements.
	target := self oneOf: elements.
	choice := random nextInteger: 3.
	choice = 1 ifFalse: [ target parent addNode: element copy before: target ].
	choice = 2 ifFalse: [ element parent removeNode: element ]
]

{ #category : 'damaging' }
DMNDamager >> damageElementsOf: aString [
	"Leave out, repeat or move a whole element, so that the text is still XML. The parser refuses some texts, and some copies of elements."

	^ [
		  | document |
		  document := (XMLDOMParser on: aString) parseDocument.
		  self damageDocument: document.
		  document asString ]
		  on: XMLException
		  do: [ aString ]
]

{ #category : 'damaging' }
DMNDamager >> damageExpressionOf: aString [
	"Change what stands in an element text."

	| ranges range text |
	ranges := aString allRangesOfRegexMatches: 'text>[^<>]+<'.
	ranges ifEmpty: [ ^ aString ].
	range := self oneOf: ranges.
	text := (random nextInteger: 3) = 1
		        ifTrue: [ self escape: self nextExpression ]
		        ifFalse: [ self damageSignsOf: (aString copyFrom: range first + 5 to: range last - 1) ].
	^ aString copyReplaceFrom: range first + 5 to: range last - 1 with: text
]

{ #category : 'damaging' }
DMNDamager >> damageLinesOf: aString [
	"Leave out, repeat or move a few lines, which are most often whole elements."

	| lines start end part choice |
	aString isEmpty ifTrue: [ ^ aString ].
	lines := aString lines.
	start := random nextInteger: lines size.
	end := start + (random nextInteger: 4) - 1 min: lines size.
	part := lines copyFrom: start to: end.
	choice := random nextInteger: 3.
	choice = 1 ifFalse: [ lines := lines copyReplaceFrom: start to: end with: #(  ) ].
	choice = 2 ifFalse: [
			start := random nextInteger: lines size + 1.
			lines := lines copyReplaceFrom: start to: start - 1 with: part ].
	^ String lf join: lines
]

{ #category : 'damaging' }
DMNDamager >> damageSignsOf: aString [
	"Leave out, repeat, move or replace a few signs."

	| start end part choice |
	aString isEmpty ifTrue: [ ^ '(' ].
	start := random nextInteger: aString size.
	end := start + (random nextInteger: 8) - 1 min: aString size.
	part := aString copyFrom: start to: end.
	choice := random nextInteger: 10.
	choice = 1 ifTrue: [ ^ aString first: start ].
	choice <= 4 ifTrue: [ ^ aString copyReplaceFrom: start to: end with: '' ].
	choice <= 6 ifTrue: [ ^ aString copyReplaceFrom: start to: end with: (self oneOf: self strangeParts) ].
	choice = 7 ifTrue: [ ^ aString copyReplaceFrom: start to: end with: part , part ].
	start := random nextInteger: aString size.
	^ aString copyReplaceFrom: start to: start - 1 with: part
]

{ #category : 'private' }
DMNDamager >> escape: aString [

	^ ((aString copyReplaceAll: '&' with: '&amp;') copyReplaceAll: '<' with: '&lt;') copyReplaceAll: '>' with: '&gt;'
]

{ #category : 'damaging' }
DMNDamager >> exchangeAttributesOf: aString [
	"Give one attribute the value of another one."

	| ranges from to |
	ranges := aString allRangesOfRegexMatches: '"[^"<>]*"'.
	ranges ifEmpty: [ ^ aString ].
	from := self oneOf: ranges.
	to := self oneOf: ranges.
	^ aString copyReplaceFrom: to first to: to last with: (aString copyFrom: from first to: from last)
]

{ #category : 'accessing' }
DMNDamager >> nextExpression [
	"Answer a text that was an expression before I changed some signs of it."

	| text |
	text := maker next.
	(random nextInteger: 3) timesRepeat: [ text := self damageSignsOf: text ].
	^ text
]

{ #category : 'accessing' }
DMNDamager >> nextModel [
	"Answer a text that was a model before I changed it."

	| text |
	text := self oneOf: models.
	(random nextInteger: 3) timesRepeat: [
			text := self
				        perform: (self oneOf:
						         #( damageSignsOf: damageLinesOf: damageElementsOf: damageElementsOf: damageElementsOf: exchangeAttributesOf:
						            exchangeAttributesOf: damageExpressionOf: damageExpressionOf: damageExpressionOf: ))
				        with: text ].
	^ text
]

{ #category : 'private' }
DMNDamager >> oneOf: aCollection [

	^ aCollection at: (random nextInteger: aCollection size)
]

{ #category : 'initialization' }
DMNDamager >> setSeed: anInteger [

	random := Random seed: anInteger.
	maker := FEELExpressionMaker seed: anInteger.
	models := (((DMNRepository directory / 'tck') allFiles select: [ :each | each extension = 'dmn' ]) sorted: [ :each | each fullName ] ascending)
		          collect: [ :each | each contents ]
]

{ #category : 'private' }
DMNDamager >> strangeParts [

	^ #( '(' ')' '[' ']' '{' '}' '"' ',' '.' '..' '@' '?' '-' '**' '< ' '>' '=' 'null' 'item' 'partial' ' in ' ' and ' ' instance of ' 'for i in '
	     ' return ' 'if ' 'function(' '999999999999999999999' '1e9999' '0.0000000001' '\u' '\U110000' '&' '&amp;' ';' '/*' '*/' '//' '' )
		  , {
			  (String with: (Character value: 0)).
			  (String with: (Character value: 16r1F40E)).
			  (String with: (Character value: 160)).
			  String lf }
]
