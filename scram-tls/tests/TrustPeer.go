// Independent disposable TLS1.3 negative peer. No Mongo bytes should arrive
// before a verified handshake, and no plaintext downgrade is allowed.
package main
import (
 "bufio"
 "crypto/tls"
 "fmt"
 "net"
 "os"
 "time"
)
type peekConn struct { net.Conn; r *bufio.Reader }
func (c *peekConn) Read(b []byte)(int,error){return c.r.Read(b)}
func main(){
 if len(os.Args)!=4 { panic("fixture arguments") }
 cert,err:=tls.LoadX509KeyPair(os.Args[1],os.Args[2]);if err!=nil{panic("fixture certificate")}
 listen,err:=net.Listen("tcp4","127.0.0.1:0");if err!=nil{panic("fixture listen")};defer listen.Close()
 if err:=os.WriteFile(os.Args[3],[]byte(listen.Addr().String()),0600);err!=nil{panic("fixture address")}
 for i:=0;i<2;i++{
  if err:=listen.(*net.TCPListener).SetDeadline(time.Now().Add(5*time.Second));err!=nil{panic("fixture listener deadline")}
  conn,err:=listen.Accept();if err!=nil{panic("fixture accept")};_ = conn.SetDeadline(time.Now().Add(4*time.Second))
  reader:=bufio.NewReader(conn);prefix,err:=reader.Peek(3)
  if err!=nil||prefix[0]!=22||prefix[1]!=3 {conn.Close();panic("plaintext or no ClientHello")}
  secure:=tls.Server(&peekConn{Conn:conn,r:reader},&tls.Config{Certificates:[]tls.Certificate{cert},MinVersion:tls.VersionTLS13,MaxVersion:tls.VersionTLS13})
  if err:=secure.Handshake();err==nil {secure.Close();panic("wrong trust unexpectedly completed handshake")}
  conn.Close()
 }
 fmt.Println("Independent TLS peer: 2 ClientHello-only trust refusals, no completed handshake or plaintext")
}
