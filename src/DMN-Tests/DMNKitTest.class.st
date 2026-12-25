"
I run one case of the official kit. My suite is made from the files in the folder `tck`: it has one test for each case of the compliance levels 2 and 3, and nobody writes one by hand. A case in the list of exceptions must fail: when it passes, it does not belong there any longer.

	DMNKitTest suite run.
	(DMNKitTest kitCase: (DMNKit new caseNamed: '0001-input-data-string-test-01/001')) run

Instance Variables
	kitCase: a DMNKitCase
"
Class {
	#name : 'DMNKitTest',
	#superclass : 'TestCase',
	#instVars : [
		'kitCase'
	],
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'instance creation' }
DMNKitTest class >> buildSuite [
	"One test for each case of the kit."

	| suite |
	suite := self suiteClass named: self name.
	DMNKit new cases do: [ :each | suite addTest: (self kitCase: each) ].
	^ suite
]

{ #category : 'instance creation' }
DMNKitTest class >> kitCase: aDMNKitCase [

	^ (self selector: #testCase) setKitCase: aDMNKitCase
]

{ #category : 'printing' }
DMNKitTest >> printOn: aStream [

	aStream << self class name << '(' << kitCase path << ')'
]

{ #category : 'initialization' }
DMNKitTest >> setKitCase: aDMNKitCase [

	kitCase := aDMNKitCase
]

{ #category : 'tests' }
DMNKitTest >> testCase [
	"A case with a reason to fail must fail: otherwise the list of the exceptions is out of date."

	kitCase exception ifNil: [ self assert: kitCase problem equals: nil ] ifNotNil: [ self deny: kitCase problem equals: nil ]
]

{ #category : 'accessing' }
DMNKitTest >> timeLimit [
	"All cases together share the time of a class in some runners."

	^ 5 minutes
]
