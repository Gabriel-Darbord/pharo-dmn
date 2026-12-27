"
I am a row of a decision table.

Instance Variables
	number: 1 for the first rule
	conditions: the texts of the cells below the inputs
	tests: the FEELUnaryTests of these texts
	results: an Array of DMNLiteral, one for each output
	annotations: the remarks
"
Class {
	#name : 'DMNRule',
	#superclass : 'DMNElement',
	#instVars : [
		'number',
		'conditions',
		'tests',
		'results',
		'annotations'
	],
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNRule class >> kind [

	^ 'rule'
]

{ #category : 'accessing' }
DMNRule >> annotations [

	^ annotations
]

{ #category : 'accessing' }
DMNRule >> annotations: someStrings [

	annotations := someStrings
]

{ #category : 'enumerating' }
DMNRule >> children [

	^ results
]

{ #category : 'compiling' }
DMNRule >> compileWith: aDMNCompiler names: aFEELNames [
	"A cell sees the value of its input under the name ?."

	tests := conditions
		         with: owner inputs asArray
		         collect: [ :text :input | aDMNCompiler testsFor: text names: (aFEELNames with: '?' type: input staticType) in: self ].
	results do: [ :each | each compileWith: aDMNCompiler names: aFEELNames ]
]

{ #category : 'accessing' }
DMNRule >> conditions [
	"The texts of the cells below the inputs."

	^ conditions
]

{ #category : 'initialization' }
DMNRule >> conditions: someStrings results: someExpressions [

	conditions := someStrings asArray.
	results := someExpressions collect: [ :each | self own: each asDMNExpression ] as: Array
]

{ #category : 'analysis' }
DMNRule >> givesSameAs: aDMNRule [
	"Say whether my results are always those of the other rule. Answer nil when only a run can tell."

	| answers |
	answers := owner outputs asArray collectWithIndex: [ :output :index |
		           output is: (results at: index) sameAs: (aDMNRule results at: index) ].
	(answers includes: false) ifTrue: [ ^ false ].
	^ (answers includes: nil) ifFalse: [ true ]
]

{ #category : 'initialization' }
DMNRule >> initialize [

	super initialize.
	annotations := #(  )
]

{ #category : 'accessing' }
DMNRule >> number [

	^ number
]

{ #category : 'accessing' }
DMNRule >> number: anInteger [

	number := anInteger
]

{ #category : 'accessing' }
DMNRule >> results [

	^ results
]

{ #category : 'accessing' }
DMNRule >> tests [
	"The FEELUnaryTests of my conditions."

	^ tests
]

{ #category : 'printing' }
DMNRule >> title [

	^ 'rule {1}' format: { number }
]
