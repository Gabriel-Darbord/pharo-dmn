"
I tell what one rule did in a run of its table.

Instance Variables
	rule: a DMNRule
	scope: the FEELScope of the table
	cells: an Array that says for each condition whether the input passed: true, false, or nil where FEEL has no answer
	results: an Array with the value of each output, or nil when the table did not need them
	isSelected: whether the hit policy took my results
"
Class {
	#name : 'DMNRuleResult',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'cells',
		'results',
		'isSelected',
		'scope'
	],
	#category : 'DMN-Running',
	#package : 'DMN',
	#tag : 'Running'
}

{ #category : 'printing' }
DMNRuleResult >> cellTexts [
	"The text of each condition, with what it says to its input."

	^ rule conditions with: cells collect: [ :condition :cell |
			  '{1} -> {2}' format: {
					  condition trimBoth.
					  (self wordFor: cell) } ]
]

{ #category : 'accessing' }
DMNRuleResult >> cells [
	"For each condition true, false, or nil where FEEL has no answer."

	^ cells
]

{ #category : 'evaluating' }
DMNRuleResult >> evaluate [
	"Find the values of my outputs."

	results ifNotNil: [ ^ self ].
	results := scope run
		           within: rule
		           do: [
		           rule results
			           with: rule owner outputs asArray
			           collect: [ :result :output | output check: (result valueIn: scope) in: scope ] ]
]

{ #category : 'printing' }
DMNRuleResult >> explainOn: aStream [

	aStream << 'rule '.
	aStream print: self number.
	aStream << self verdict << ': '.
	self cellTexts do: [ :each | aStream << each ] separatedBy: [ aStream << ', ' ]
]

{ #category : 'testing' }
DMNRuleResult >> isMatch [

	^ cells allSatisfy: [ :each | each == true ]
]

{ #category : 'testing' }
DMNRuleResult >> isSelected [

	^ isSelected
]

{ #category : 'accessing' }
DMNRuleResult >> number [

	^ rule number
]

{ #category : 'printing' }
DMNRuleResult >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: rule title.
	self isMatch ifTrue: [ aStream nextPutAll: ' matches' ].
	aStream nextPut: $)
]

{ #category : 'evaluating' }
DMNRuleResult >> ranks [
	"The places of my results among the values of the outputs."

	| ranks |
	self evaluate.
	ranks := OrderedCollection new.
	rule owner outputs with: results do: [ :output :value | output tests ifNotNil: [ ranks add: (output rankOf: value in: scope) ] ].
	^ ranks
]

{ #category : 'accessing' }
DMNRuleResult >> results [
	"The value of each output, or nil when the table did not need me."

	^ results
]

{ #category : 'accessing' }
DMNRuleResult >> rule [

	^ rule
]

{ #category : 'evaluating' }
DMNRuleResult >> select [

	isSelected := true
]

{ #category : 'initialization' }
DMNRuleResult >> setRule: aDMNRule inputs: someValues scope: aFEELScope [
	"Look at every cell, so that a person can see all of them. The problems behind a cell that does not pass are no news: the rule does not count anyway."

	rule := aDMNRule.
	scope := aFEELScope.
	isSelected := false.
	cells := Array new: someValues size.
	aFEELScope run within: aDMNRule do: [
			rule tests doWithIndex: [ :test :index |
					cells at: index put: (((cells first: index - 1) includes: false)
							 ifTrue: [ aFEELScope run withoutProblems: [ test does: (someValues at: index) matchIn: aFEELScope ] ]
							 ifFalse: [ test does: (someValues at: index) matchIn: aFEELScope ]) ] ]
]

{ #category : 'evaluating' }
DMNRuleResult >> value [
	"With one output its value, otherwise a context."

	| context |
	self evaluate.
	results size = 1 ifTrue: [ ^ results first ].
	context := OrderedDictionary new.
	rule owner outputs with: results do: [ :output :value | context at: output name put: value ].
	^ context
]

{ #category : 'printing' }
DMNRuleResult >> verdict [

	isSelected ifTrue: [ ^ ' matches, and is taken' ].
	^ self isMatch
		  ifTrue: [ ' matches' ]
		  ifFalse: [ '' ]
]

{ #category : 'printing' }
DMNRuleResult >> wordFor: aBoolean [
	"What a cell says to its input."

	aBoolean ifNil: [ ^ 'no answer' ].
	^ aBoolean
		  ifTrue: [ 'yes' ]
		  ifFalse: [ 'no' ]
]
