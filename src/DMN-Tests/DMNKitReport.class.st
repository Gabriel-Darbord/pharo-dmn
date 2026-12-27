"
I am the results of one engine on the official kit, as the folder `TestResults` of the kit keeps them.

	(DMNKitReport in: '/tmp/tck/TestResults/Drools/10.2.0' asFileReference) numberOf: 'SUCCESS'.

Instance Variables
	name: the name of the product
	version: its version
	date: the day of the results, such as '2026-04-27'
	statuses: a Dictionary from the path of a case to its status, such as 'SUCCESS'
"
Class {
	#name : 'DMNKitReport',
	#superclass : 'Object',
	#instVars : [
		'name',
		'version',
		'date',
		'statuses'
	],
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'instance creation' }
DMNKitReport class >> in: aDirectory [
	"Read the two files that the kit keeps for each version of an engine."

	| properties |
	properties := self propertiesIn: (aDirectory / 'tck_results.properties') contents.
	^ self new
		  setName: (properties at: 'product.name')
		  version: (properties at: 'product.version')
		  date: (properties at: 'last.update')
		  statuses: (self statusesIn: (aDirectory / 'tck_results.csv') contents);
		  yourself
]

{ #category : 'instance creation' }
DMNKitReport class >> of: aKit [
	"Answer the results of this library."

	^ self new
		  setName: 'DMN for Pharo'
		  version: ''
		  date: Date today yyyymmdd
		  statuses: (self statusesIn: (String streamContents: [ :stream | aKit writeResultsOn: stream ]));
		  yourself
]

{ #category : 'private' }
DMNKitReport class >> propertiesIn: aString [

	| properties |
	properties := Dictionary new.
	aString linesDo: [ :line | (line includes: $=) ifTrue: [ properties at: (line copyUpTo: $=) put: (line copyAfter: $=) trimBoth ] ].
	^ properties
]

{ #category : 'private' }
DMNKitReport class >> statusesIn: aString [
	"A line has the folder, the file, the case, the status and a remark. Some engines write no quotes. The first four hold no comma."

	| statuses |
	statuses := Dictionary new.
	aString linesDo: [ :line |
			| fields |
			fields := (line splitOn: $,) collect: [ :each | each copyWithout: $" ].
			(fields size > 3 and: [ fields first includesSubstring: 'compliance-level-' ]) ifTrue: [
					statuses
						at: ('/' join: {
									 fields second.
									 fields third })
						put: fields fourth ] ].
	^ statuses
]

{ #category : 'accessing' }
DMNKitReport >> date [

	^ date
]

{ #category : 'testing' }
DMNKitReport >> hasCases [

	^ statuses isNotEmpty
]

{ #category : 'accessing' }
DMNKitReport >> name [

	^ name
]

{ #category : 'accessing' }
DMNKitReport >> numberOf: aStatus [

	^ statuses occurrencesOf: aStatus
]

{ #category : 'testing' }
DMNKitReport >> passes: aCase [

	^ (self statusOf: aCase) = 'SUCCESS'
]

{ #category : 'printing' }
DMNKitReport >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ' ' << version << ')'
]

{ #category : 'initialization' }
DMNKitReport >> setName: aString version: aVersion date: aDate statuses: aDictionary [

	name := aString.
	version := aVersion.
	date := aDate.
	statuses := aDictionary
]

{ #category : 'accessing' }
DMNKitReport >> statusOf: aCase [
	"Answer nil when the engine says nothing about the case, which may be younger than its report."

	^ statuses at: aCase path ifAbsent: [ nil ]
]

{ #category : 'accessing' }
DMNKitReport >> title [

	^ version ifEmpty: [ name ] ifNotEmpty: [
			  '{1} {2}' format: {
					  name.
					  version } ]
]

{ #category : 'accessing' }
DMNKitReport >> version [

	^ version
]
