"
I am a column of results. The order of my values ranks the results for the hit policies PRIORITY and OUTPUT ORDER.

Instance Variables
	default: a DMNLiteral for the case that no rule matches, or nil
"
Class {
	#name : 'DMNOutputColumn',
	#superclass : 'DMNColumn',
	#instVars : [
		'default'
	],
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNOutputColumn class >> kind [

	^ 'output'
]

{ #category : 'enumerating' }
DMNOutputColumn >> children [

	^ default ifNil: [ #(  ) ] ifNotNil: [ { default } ]
]

{ #category : 'compiling' }
DMNOutputColumn >> compileWith: aDMNCompiler names: aFEELNames [

	super compileWith: aDMNCompiler names: aFEELNames.
	default ifNotNil: [ default compileWith: aDMNCompiler names: aFEELNames ]
]

{ #category : 'accessing' }
DMNOutputColumn >> default [

	^ default
]

{ #category : 'accessing' }
DMNOutputColumn >> default: anObject [
	"Take a DMNLiteral, a text of FEEL, or nil."

	default := self own: (anObject ifNotNil: [ anObject asDMNExpression ])
]

{ #category : 'evaluating' }
DMNOutputColumn >> defaultIn: aFEELScope [

	^ default ifNotNil: [ self check: (default valueIn: aFEELScope) in: aFEELScope ]
]

{ #category : 'accessing' }
DMNOutputColumn >> heading [
	"The text above my cells."

	name ifNotNil: [ ^ name ].
	^ label ifNil: [ owner outputTitle ]
]

{ #category : 'analysis' }
DMNOutputColumn >> is: aDMNExpression sameAs: anotherDMNExpression [
	"Say whether both cells give the same value in every run, or never do. Answer nil when only a run can tell."

	| scope |
	aDMNExpression text trimBoth = anotherDMNExpression text trimBoth ifTrue: [ ^ true ].
	(aDMNExpression isConstant and: [ anotherDMNExpression isConstant ]) ifFalse: [ ^ nil ].
	scope := FEELScope run: FEELRun new bindings: Dictionary new.
	^ FEELType
		  is: (self check: (aDMNExpression valueIn: scope) in: scope)
		  sameAs: (self check: (anotherDMNExpression valueIn: scope) in: scope)
]

{ #category : 'evaluating' }
DMNOutputColumn >> rankOf: aValue in: aFEELScope [
	"Answer the place of the value among my values. A value that does not stand there comes last."

	tests isAny ifTrue: [ ^ 1 ].
	^ (1 to: tests tests size)
		  detect: [ :index | ((tests tests at: index) does: aValue matchIn: (aFEELScope with: '?' value: aValue)) == true ]
		  ifNone: [ tests tests size + 1 ]
]
