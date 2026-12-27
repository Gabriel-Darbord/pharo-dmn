"
I test the comparison with other engines, with two small reports in memory: one engine writes quotes, and the other does not. A third engine has no cases.
"
Class {
	#name : 'DMNKitComparisonTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory'
	],
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'running' }
DMNKitComparisonTest >> setUp [

	super setUp.
	directory := FileSystem memory root.
	self
		write: 'Quoted'
		cases: '"compliance-level-2/0001-input-data-string","0001-input-data-string-test-01","001","ERROR","one, two"'.
	self write: 'Bare' cases: 'TestCases/compliance-level-2/0001-input-data-string,0001-input-data-string-test-01,001,ERROR,""
TestCases/compliance-level-2/0002-input-data-number,0002-input-data-number-test-01,001,SUCCESS,""'.
	self write: 'Old' cases: ''
]

{ #category : 'tests' }
DMNKitComparisonTest >> testCasesThatMostFail [

	self
		assertCollection: (DMNKitComparison in: directory) casesThatMostFail asArray
		equals: #( '0001-input-data-string-test-01/001' )
]

{ #category : 'tests' }
DMNKitComparisonTest >> testTable [

	| lines |
	lines := (DMNKitComparison in: directory) table lines.
	self assert: lines size equals: 5.
	self assert: (lines third beginsWith: '| Bare 1.0 | 2026-01-31 | 1 | 1 | ').
	self assert: (lines fourth beginsWith: '| Quoted 1.0 | 2026-01-31 | 0 | 1 | ').
	self assert: (lines fifth beginsWith: '| DMN for Pharo | ')
]

{ #category : 'running' }
DMNKitComparisonTest >> write: aName cases: aString [

	| folder |
	folder := (directory / aName / '1.0') ensureCreateDirectory.
	folder / 'tck_results.csv' writeStreamDo: [ :stream | stream << aString ].
	folder / 'tck_results.properties' writeStreamDo: [ :stream |
			stream << ('product.name={1}
product.version=1.0
product.url=https\://example.org
last.update=2026-01-31' format: { aName }) ]
]
