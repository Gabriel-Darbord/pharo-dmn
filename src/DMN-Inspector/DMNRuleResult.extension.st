Extension { #name : 'DMNRuleResult' }

{ #category : '*DMN-Inspector' }
DMNRuleResult >> colorOf: aBoolean [
	"The colors let the background of a light and of a dark theme through."

	aBoolean ifNil: [ ^ Color orange alpha: 0.25 ].
	^ aBoolean
		  ifTrue: [ Color green alpha: 0.25 ]
		  ifFalse: [ Color red alpha: 0.15 ]
]

{ #category : '*DMN-Inspector' }
DMNRuleResult >> matchText [

	isSelected ifTrue: [ ^ 'taken' ].
	^ self isMatch
		  ifTrue: [ 'matches' ]
		  ifFalse: [ '' ]
]

{ #category : '*DMN-Inspector' }
DMNRuleResult >> resultTextAt: anInteger [
	"The text of the cell, and its value when the table needed it and it says more."

	| text value |
	text := (rule results at: anInteger) text trimBoth.
	results ifNil: [ ^ text ].
	value := FEELType shortTextOf: (results at: anInteger).
	^ value = text
		  ifTrue: [ text ]
		  ifFalse: [
				  '{1} = {2}' format: {
						  text.
						  value } ]
]

{ #category : '*DMN-Inspector' }
DMNRuleResult >> rowColor [

	^ self isMatch
		  ifTrue: [ self colorOf: true ]
		  ifFalse: [ Color transparent ]
]
