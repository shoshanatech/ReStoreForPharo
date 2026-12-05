Extension { #name : 'Object' }

{ #category : '*SSW ReStore Write Barrier' }
Object >> dbImmutabilityHandler [

	^self propertyAt: #dbImmutabilityHandler ifAbsent: [nil]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> dbImmutabilityHandler: anObject [

	self propertyAt: #dbImmutabilityHandler put: anObject
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> isDBImmutable: aBoolean proxy: aDBProxy [

	self isImmutable: aBoolean.

	(aDBProxy _reStore tableForClass: self class) ifNotNil: [ :table |
		| nestedObjects |
		nestedObjects := IdentitySet new.
		table dataFields do: [ :each |
			each accessor isInlined ifTrue: [
				nestedObjects add: (each accessor shallowValueIn: self) ].
			each targetClass isMutableDirectlyPersistedNonBaseClass ifTrue: [
				nestedObjects add: (each accessor valueIn: self) ] ].
		nestedObjects do: [ :inlinedObj |
			inlinedObj ifNotNil: [ "The inlined object is of a class that may have its own table,
				but *this* one is not actually stored that way, does not have a proxy,
				and its fields are all reflected in our table. So, if we send
				#isDBImmutable:proxy: to it, it will redo all the work we just did."
				inlinedObj
					isImmutable: aBoolean;
					dbImmutabilityHandler: aDBProxy ] ] ]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> modificationForbiddenFor: selector index: index value: value [

	^ (self _dbProxyIfNone: [ self dbImmutabilityHandler ])
		  ifNil: [
		  super modificationForbiddenFor: selector index: index value: value ]
		  ifNotNil: [ :proxy |
			  proxy _reStore transactionCritical: [
				  proxy _reStore markProxyDirty: proxy ].
			  self perform: selector withArguments: {
					  index.
					  value } ]
]

{ #category : '*SSW ReStore Write Barrier' }
Object >> whileMutableDo: aNiladicBlock [ 
	"Evaluate and answer the result of the <niladicBlock> argument while the receiver is 
	temporarily made mutable."

	^self isImmutable 
		ifTrue: 
			[self isImmutable: false.
			aNiladicBlock ensure: [self isImmutable: true]]
		ifFalse: [aNiladicBlock value]
]
